#!/bin/bash
# ================================================================
#  aplicar_parches.sh — aplica los parches locales del despliegue
#  sobre el código del repo (hacen falta tras un clone/pull limpio).
#
#  Uso:
#     bash aplicar_parches.sh            # aplica los que falten + reinicia
#     bash aplicar_parches.sh --check    # solo informa
#     bash aplicar_parches.sh --no-restart
# ================================================================
. "$(dirname "${BASH_SOURCE[0]}")/_entorno.sh"

PATCH_DIR="$BASE/patches"
CHECK_ONLY=0
RESTART=1
for a in "$@"; do
    [ "$a" = "--check" ] && CHECK_ONLY=1
    [ "$a" = "--no-restart" ] && RESTART=0
done

echo "==============================================="
echo "  SINAGERSAT — parches locales"
echo "  repo: $REPO"
echo "==============================================="
cd "$REPO" || { echo "  no existe $REPO (ajusta SINAGERSAT_REPO_DIR en sizing.conf)"; exit 1; }

[ -d "$PATCH_DIR" ] || { echo "  no existe $PATCH_DIR"; exit 1; }
APLICADOS=0; PENDIENTES=0; FALLIDOS=0

for p in "$PATCH_DIR"/*.patch; do
    name=$(basename "$p")
    if git apply --reverse --check "$p" >/dev/null 2>&1; then
        echo "  [ya aplicado] $name"
        APLICADOS=$((APLICADOS+1))
    elif git apply --check "$p" >/dev/null 2>&1; then
        echo "  [pendiente]   $name"
        PENDIENTES=$((PENDIENTES+1))
        if [ "$CHECK_ONLY" = "0" ]; then
            git apply "$p" && echo "     -> aplicado" || { echo "     -> FALLÓ"; FALLIDOS=$((FALLIDOS+1)); }
        fi
    else
        echo "  [!] $name no encaja: el upstream cambió esa zona."
        echo "      Ver a mano:  git diff -- $name"
        FALLIDOS=$((FALLIDOS+1))
    fi
done

echo "-----------------------------------------------"
echo "  ya aplicados: $APLICADOS | pendientes: $PENDIENTES | problemas: $FALLIDOS"
git status --short | sed 's/^/    /'
echo "-----------------------------------------------"

if [ "$CHECK_ONLY" = "1" ]; then
    echo "  (--check: no se modificó nada)"
    exit 0
fi

if [ "$APLICADOS" = "0" ] && [ "$PENDIENTES" = "0" ] && [ "$FALLIDOS" = "0" ]; then
    echo "  Nada que hacer."
    exit 0
fi

if [ "$RESTART" = "1" ] && [ "$PENDIENTES" != "0" ]; then
    echo "  Reiniciando servicios para cargar los parches..."
    supervisorctl restart sinagersat:sinagersat-api sinagersat:motoria-embeddings >/dev/null 2>&1 \
        && echo "  [OK] reiniciado" || echo "  [!] reiniciar a mano: supervisorctl restart sinagersat:sinagersat-api sinagersat:motoria-embeddings"
elif [ "$PENDIENTES" != "0" ]; then
    echo "  (--no-restart) Recordar: supervisorctl restart sinagersat:sinagersat-api sinagersat:motoria-embeddings"
fi
