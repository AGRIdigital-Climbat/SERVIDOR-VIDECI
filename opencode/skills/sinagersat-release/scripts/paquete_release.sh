#!/usr/bin/env bash
# paquete_release.sh — arma el paquete de traspaso DEV -> producción (SINAGERSAT).
# Uso (en el servidor de desarrollo):
#     bash paquete_release.sh <base_ref> [nuevo_ref]
#     bash paquete_release.sh 5635888              # base..HEAD
#     bash paquete_release.sh 5635888 v2.64.0 --sin-bd
set -euo pipefail

BASE="${1:?falta la referencia base (commit/tag que está desplegado)}"
NUEVO="${2:-HEAD}"
SIN_BD=0
for a in "$@"; do [ "$a" = "--sin-bd" ] && SIN_BD=1; done

[ -d .git ] || { echo "ejecutar dentro del repositorio SINAGERSAT"; exit 1; }
git rev-parse --verify "$BASE^{commit}" >/dev/null
git rev-parse --verify "${NUEVO}^{commit}" >/dev/null
BASE_SHA=$(git rev-parse --short "$BASE^{commit}")
NUEVO_SHA=$(git rev-parse --short "${NUEVO}^{commit}")
VER=$(git describe --tags --exact-match "$NUEVO" 2>/dev/null || echo "rango-$NUEVO_SHA")
FECHA=$(date +%Y%m%d)
OUT="$PWD/sinagersat-release-$VER-$FECHA"
rm -rf "$OUT"; mkdir -p "$OUT/parches" "$OUT/migraciones" "$OUT/info"

echo "== 1. historial y delta =="
git log --oneline "$BASE_SHA..$NUEVO_SHA"        > "$OUT/info/commits.txt"
git diff --stat  "$BASE_SHA..$NUEVO_SHA"         > "$OUT/info/diff_stat.txt"
git diff --name-status "$BASE_SHA..$NUEVO_SHA"   > "$OUT/info/archivos.txt"
wc -l < "$OUT/info/commits.txt" | xargs echo "   commits:"

echo "== 2. parches aplicables (git am) =="
git format-patch "$BASE_SHA..$NUEVO_SHA" -o "$OUT/parches" >/dev/null
ls -1 "$OUT/parches" | wc -l | xargs echo "   parches:"

echo "== 3. costuras: deps / env / migraciones =="
git diff "$BASE_SHA..$NUEVO_SHA" -- requirements.txt  > "$OUT/info/diff_requirements.txt"
git diff "$BASE_SHA..$NUEVO_SHA" -- .env.example      > "$OUT/info/diff_env_example.txt"
git diff --name-only "$BASE_SHA..$NUEVO_SHA" -- database/migrations despliegue/migraciones \
    | tee "$OUT/info/diff_migraciones.txt" | while read -r f; do
        [ -n "$f" ] && [ -f "$f" ] && cp -v "$f" "$OUT/migraciones/"
    done

echo "== 4. estado de dependencias (para comparar, no para instalar a ciegas) =="
if [ -x venv/bin/pip ]; then venv/bin/pip freeze > "$OUT/info/pip_freeze_dev.txt"; fi
if [ -x venv/bin/python ]; then venv/bin/python -c "import torch;print('torch',torch.__version__)" \
    > "$OUT/info/torch_dev.txt" 2>/dev/null || true; fi

echo "== 5. contrato HTTP (si la API de dev está arriba) =="
PORT="${PUERTO_API:-8000}"
if curl -fsS -m 10 "http://127.0.0.1:$PORT/openapi.json" -o "$OUT/info/openapi_dev.json" 2>/dev/null; then
    python3 - "$OUT" <<'PY'
import json, os, sys
o = sys.argv[1]
d = json.load(open(os.path.join(o, "info", "openapi_dev.json")))
ops = sorted(f"{m.upper()} {p}" for p, mm in d["paths"].items() for m in mm)
open(os.path.join(o, "info", "rutas_dev.txt"), "w").write("\n".join(ops) + "\n")
print(f"   rutas: {len(d['paths'])}  operaciones: {len(ops)}")
PY
else
    echo "   (API de dev no respondió en :$PORT — omitido; no es bloqueante)"
fi

echo "== 6. esquema de BD (schema-only, para detectar deriva) =="
if [ "$SIN_BD" = "0" ] && command -v pg_dump >/dev/null; then
    # la contraseña se pasa por entorno o se lee de DATABASE_URL; no se hardcodea
    if [ -z "${PGPASSWORD:-}" ] && [ -f .env ]; then
        DBU_DEV=$(grep -E '^DATABASE_URL=' .env | cut -d= -f2-)
        PGPASSWORD=$(printf %s "$DBU_DEV" | sed -n 's|.*://[^:]*:\([^@]*\)@.*|\1|p')
        export PGPASSWORD
    fi
    U="${BD_USUARIO:-sinagersat}"; D="${BD_NOMBRE:-db_sinagersat}"
    if pg_dump -h 127.0.0.1 -U "$U" -d "$D" --schema-only > "$OUT/info/schema_dev.sql" 2>/dev/null; then
        echo "   schema_dev.sql: $(wc -l < "$OUT/info/schema_dev.sql") líneas"
    else
        echo "   (no se pudo volcar el esquema — omitido)"; rm -f "$OUT/info/schema_dev.sql"
    fi
fi

echo "== 7. MANIFIESTO pre-rellenado =="
MIG=$(cd "$OUT/migraciones" && ls -1 *.sql 2>/dev/null | grep -v rollback | sed 's/^/    /' | paste -sd'\n' -)
{
cat <<EOF
---
formato: sinagersat-release
version_manifest: 1
release: $VER
base_commit: $BASE_SHA
nuevo_commit: $NUEVO_SHA
rama: $(git rev-parse --abbrev-ref HEAD)
fecha: $(date +%F)
autor: $(git config user.name || echo "<completar>")
resumen: "<UNA línea: qué cambia y por qué>"
tipo: [$( [ -n "$MIG" ] && echo "migraciones, " )codigo$( [ -s "$OUT/info/diff_requirements.txt" ] && echo ", dependencias" )$( [ -s "$OUT/info/diff_env_example.txt" ] && echo ", env" )]
migraciones:
EOF
if [ -n "${MIG// /}" ]; then
  ( cd "$OUT/migraciones"; for f in *.sql; do case "$f" in *_rollback.sql) continue;; esac
    printf '  - archivo: database/migrations/%s\n    sha256: %s\n    aplicada_en_dev: <SI/NO>\n    idempotente: <SI/NO>\n    destructivo: <SI/NO>\n' \
      "$f" "$(sha256sum "$f" | cut -c1-64)"
  done )
else
  echo "  []"
fi
cat <<'EOF'
dependencias:
  cambios: <ningunos | "sqlalchemy>=2.0,<2.1">
  requiere_pip_install: <si/no>
entorno:
  nuevas: []
contrato:
  rompe: <si/no>
  rutas_nuevas: []
  rutas_eliminadas: []
  campos_renombrados: []
  clientes_afectados: []
datos:
  backfill_requerido: <si/no>
verificacion:
  - get: /api/v1/shared/departamentos
    espera: "HTTP 200 y 9 elementos"
  - <COMPLETAR: 1 prueba específica de ESTE cambio, con valor esperado>
rollback:
  procedimiento: "git checkout <base_commit> + pg_restore del backup pre_update"
  pierde_datos: <si/no>
---

# Release — <título>

## Qué cambia (en lenguaje de negocio)
-

## Cómo lo probaste en desarrollo
-

## Qué hay que mirar en producción después de aplicar
-
EOF
} > "$OUT/MANIFIESTO.md"

( cd "$OUT" && find . -type f ! -name checksums.txt -print0 | sort -z | xargs -0 sha256sum ) \
    > "$OUT/info/checksums.txt"
find "$OUT" -type f | sort | sed "s|$OUT/||" > "$OUT/info/contenido.txt"
cd "$(dirname "$OUT")" && tar czf "$(basename "$OUT").tar.gz" "$(basename "$OUT")"
echo
echo "LISTO → $OUT.tar.gz"
echo "Pasá ese archivo a producción en /proyectos/despliegue_sinagersat/entradas/"
echo "Completá en el manifiesto: aplicada_en_dev, verificacion específica y autor."
