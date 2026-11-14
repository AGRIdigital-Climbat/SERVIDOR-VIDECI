#!/bin/bash
# ================================================================
#  instalar_config.sh — instala/regenera la configuración del sistema
#  (Supervisor) a partir de las plantillas que viven EN EL VOLUMEN.
#
#  ¿Para qué?  Los archivos de /etc NO viajan al clonar el despliegue a
#  otro servidor: solo viaja el volumen (/proyectos/...). Este script
#  reconstruye /etc/supervisor/conf.d/sinagersat.conf desde
#  config/supervisor-sinagersat.template con las rutas del sitio nuevo.
#
#  Uso:
#     bash instalar_config.sh            # instala / actualiza
#     bash instalar_config.sh --check    # solo informa (no escribe)
#     SINAGERSAT_REPO_DIR=/otra/ruta bash instalar_config.sh
# ================================================================
set -e
BASE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TPL="$BASE/config/supervisor-sinagersat.template"
DEST="/etc/supervisor/conf.d/sinagersat.conf"

CHECK=0
[ "${1:-}" = "--check" ] && CHECK=1

REPO="${SINAGERSAT_REPO_DIR:-}"
if [ -z "$REPO" ] && [ -f "$BASE/sizing.conf" ]; then
    REPO=$( . "$BASE/sizing.conf" >/dev/null 2>&1; echo "${SINAGERSAT_REPO_DIR:-}" )
fi
REPO="${REPO:-/proyectos/SINAGERSAT}"

echo "=================================================="
echo "  SINAGERSAT — instalación de configuración"
echo "=================================================="
printf "  %-24s %s\n" "despliegue (BASE):" "$BASE"
printf "  %-24s %s\n" "repositorio (REPO):" "$REPO"
printf " " && echo "plantilla: $TPL"
echo   "--------------------------------------------------"

# ---------- comprobaciones previas ----------
FALLOS=0
aviso() { echo "  [!] $*"; FALLOS=$((FALLOS+1)); }
ok()    { echo "  [OK] $*"; }

[ -f "$TPL" ]            && ok "plantilla supervisor presente"        || aviso "falta $TPL"
[ -f "$BASE/sizing.conf" ] && ok "sizing.conf presente"               || aviso "falta $BASE/sizing.conf (los workers usarán defaults)"
[ -d "$REPO" ]           && ok "repo SINAGERSAT presente"             || aviso "no existe $REPO"
[ -x "$REPO/venv/bin/uvicorn" ] && ok "venv con uvicorn"              || aviso "no hay venv utilizable en $REPO/venv"
[ -f "$REPO/.env" ]      && ok ".env presente"                        || aviso "falta $REPO/.env (tokens/DB sin configurar)"
command -v supervisord >/dev/null && ok "supervisor instalado"        || aviso "instalar: apt-get install -y supervisor"
command -v nginx >/dev/null     && ok "nginx instalado"               || aviso "instalar: apt-get install -y nginx"
command -v dot >/dev/null       && ok "graphviz instalado"            || aviso "graphviz no instalado (para regenerar diagramas)"
[ -d "$BASE/datos/modelos/fastembed_cache" ] && ok "modelo embeddings en disco ($(du -sh "$BASE/datos/modelos/fastembed_cache" | cut -f1))" \
    || aviso "sin caché de modelo: el primer arranque de embeddings descargará ~241 MB"

# ---------- sizing actual ----------
if [ -f "$BASE/sizing.conf" ]; then
    . "$BASE/sizing.conf"
    echo "  ----------------------------------------------"
    for kv in "API workers|SINAGERSAT_API_WORKERS|2" \
              "embeddings workers|SINAGERSAT_EMBEDDINGS_WORKERS|1" \
              "hilos/embeddings|SINAGERSAT_EMBEDDINGS_THREADS|1" \
              "proxy puerto|SINAGERSAT_PROXY_PORT|8080"; do
        lbl=${kv%%|*}; rest=${kv#*|}; var=${rest%%|*}; def=${rest##*|}
        printf "  %-22s %s\n" "$lbl:" "${!var:-$def}"
    done
    echo "  ----------------------------------------------"
    echo "  Recalcular para la RAM/CPU de este servidor:"
    echo "     bash $BASE/scripts/calcular_sizing.sh --apply"
fi

if [ "$FALLOS" -gt 0 ]; then
    echo
    echo "  Hay $FALLOS aviso(s). Con --check no se escribe nada."
    [ "$CHECK" = "1" ] && exit 0
    printf "  ¿Continuar de todos modos? [s/N] "; read -r r
    case "$r" in [sS]*) ;; *) echo "  cancelado"; exit 1;; esac
fi

# ---------- render ----------
TMP="$(mktemp)"
sed -e "s|__BASE__|$BASE|g" -e "s|__REPO__|$REPO|g" "$TPL" > "$TMP"

if [ "$CHECK" = "1" ]; then
    echo; echo "  [--check] resultado previsto:"; sed -n '1,12p' "$TMP" | sed 's/^/    /'
    rm -f "$TMP"; exit 0
fi

mkdir -p /etc/supervisor/conf.d
if [ -f "$DEST" ] && ! diff -q "$DEST" "$TMP" >/dev/null 2>&1; then
    cp -a "$DEST" "$DEST.bak.$(date +%Y%m%d-%H%M%S)"
    echo "  [OK] config anterior respaldada en $DEST.bak.*"
fi
install -m 0644 "$TMP" "$DEST"
rm -f "$TMP"
echo "  [OK] instalado $DEST"

mkdir -p "$BASE/logs"

# ---------- aplicar en supervisor ----------
if supervisorctl status >/dev/null 2>&1; then
    supervisorctl reread
    supervisorctl update
    echo "  [OK] Supervisor recargó los programas"
    supervisorctl status || true
    echo
    echo "  Para aplicar también los NUEVOS workers:"
    echo "     supervisorctl restart sinagersat:sinagersat-api sinagersat:motoria-embeddings sinagersat:sinagersat-proxy"
else
    echo "  [i] supervisord no está corriendo. Arranque completo:"
    echo "       service postgresql start"
    echo "       supervisord -c /etc/supervisor/supervisord.conf"
    echo "     (o bash $BASE/scripts/arrancar_todo.sh)"
fi
