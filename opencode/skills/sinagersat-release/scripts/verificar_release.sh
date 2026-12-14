#!/usr/bin/env bash
# verificar_release.sh — huella + pruebas doradas de la API/BD/embeddings de ESTE servidor.
# Uso:
#     verificar_release.sh --guardar archivos.json            # baseline o estado final
#     verificar_release.sh --comparar baseline.json           # 1 si hay diferencias
#     verificar_release.sh --comparar baseline.json --admitir-diferencias
# Código de salida: 0 = aprobado, 1 = hay FAIL o diferencias con la base.
set -uo pipefail
BASE_OPS="/proyectos/despliegue_sinagersat"
REPO="/proyectos/SINAGERSAT"
ENVF="$REPO/.env"
MODO=""; GUARDAR=""; COMPARAR=""; STRICT=1
while [ $# -gt 0 ]; do case "$1" in
    --guardar) GUARDAR="$2"; shift 2;; --comparar) COMPARAR="$2"; shift 2;;
    --admitir-diferencias) STRICT=0; shift;;
    *) MODO="$1"; shift;; esac; done

URL=$(grep -E '^DATABASE_URL=' "$ENVF" | cut -d= -f2-)
PUERTO_PROXY=$( . "$BASE_OPS/sizing.conf" 2>/dev/null; echo "${SINAGERSAT_PROXY_PORT:-8080}")
PROXY="http://127.0.0.1:$PUERTO_PROXY"
TOK=$(grep -E '^EMBEDDINGS_API_KEY=' "$ENVF" | cut -d= -f2-)
MDL=$(grep -E '^EMBEDDINGS_LOCAL_MODEL=' "$ENVF" | cut -d= -f2-)
SQL() { psql "$URL" -t -A -F'|' -c "$1" 2>/dev/null; }
BODY=$(mktemp)
HTTP() { curl -s -m 25 -o "$BODY" -w '%{http_code}' "$1"; }
# valor <ruta.en.claves>   (segmento "len" => longitud de la lista)
valor() { python3 -c '
import json,sys
try:
    cur=json.load(open(sys.argv[1]))
    for k in sys.argv[2].split("."):
        cur = len(cur) if k=="len" else (cur[int(k)] if k.lstrip("-").isdigit() else cur[k])
    print(cur)
except Exception:
    print("?")
' "$BODY" "$1" 2>/dev/null || echo "?"; }

FIRMA=$(curl -fsS -m 30 "$PROXY/openapi.json" 2>/dev/null \
        | python3 -c 'import json,sys;d=json.load(sys.stdin);print(sorted(f"{m.upper()} {p}" for p,o in d["paths"].items() for m in o))' 2>/dev/null \
        | tr -d "\n" | sha256sum | cut -c1-16)
NRUTAS=$(SQL "SELECT 1" >/dev/null && curl -fsS -m 30 "$PROXY/openapi.json" | python3 -c 'import json,sys;d=json.load(sys.stdin);print(len(d["paths"]),sum(len(v) for v in d["paths"].values()))' 2>/dev/null)

declare -a CHECKS
chk() { CHECKS+=("$1|$2|$3|$4"); }   # id|tipo|esperado|obtenido

# --- API por el proxy público ---
c=$(HTTP "$PROXY/health");            chk health http "200" "$c"
c=$(HTTP "$PROXY/docs");              chk docs http "200" "$c"
c=$(HTTP "$PROXY/diagramas/");        chk diagramas http "200" "$c"
c=$(HTTP "$PROXY/api/v1/shared/departamentos"); chk deptos http "200" "$c"
chk deptos_n json "9" "$(valor data.len)"
c=$(HTTP "$PROXY/api/v1/shared/censo/poblacion/nacional")
chk censo_poblacion json "11365333" "$(valor data.poblacion)"

# --- BD ---
chk tablas sql "143" "$(SQL "SELECT count(*) FROM information_schema.tables WHERE table_schema IN ('edan','motor_ia','rea','repositorio','rida','shared','sinb','usuarios') AND table_type='BASE TABLE'")"
chk municipios sql "343" "$(SQL "SELECT count(*) FROM shared.municipio")"
chk fk sql "256" "$(SQL "SELECT count(*) FROM pg_constraint WHERE contype='f'")"
chk extensiones sql "postgis,vector" "$(SQL "SELECT string_agg(extname,',' ORDER BY extname) FROM pg_extension WHERE extname IN ('postgis','vector')")"

# --- embeddings (384D, en caliente) ---
E=$(curl -s -m 60 -X POST http://127.0.0.1:8001/v1/embeddings -H "Authorization: Bearer $TOK" \
      -H 'Content-Type: application/json' -d "{\"model\":\"$MDL\",\"input\":\"verificar\"}")
chk embeddings_d json "384" "$(printf '%s' "$E" | python3 -c 'import json,sys;d=json.load(sys.stdin);print(len(d["data"][0]["embedding"]))' 2>/dev/null || echo error)"

# --- servicios y recursos ---
chk supervisor texto "3" "$(supervisorctl status 2>/dev/null | awk '$2=="RUNNING"' | wc -l | tr -d ' ')"
chk oom_kill texto "0" "$(awk '/oom_kill/{print $2}' /sys/fs/cgroup/memory.events 2>/dev/null || echo "?")"

JSON_TMP=$(mktemp)
{ printf '{"ts":"%s","openapi_sha256_16":"%s","rutas_operaciones":"%s","checks":{\n' \
    "$(date -Is)" "${FIRMA:-none}" "${NRUTAS:-?}"
  for i in "${!CHECKS[@]}"; do IFS='|' read -r id tp esp obt <<<"${CHECKS[$i]}"
    st=OK; [ "$esp" = "$obt" ] || st=FAIL
    printf '"%s":{"tipo":"%s","esperado":"%s","obtenido":"%s","estado":"%s"}%s\n' \
      "$id" "$tp" "$esp" "$obt" "$st" "$([ $i -lt $(( ${#CHECKS[@]} - 1 )) ] && echo ,)"
  done; printf '}}\n'; } > "$JSON_TMP"

echo "openapi: ${FIRMA:-?}  rutas/ops: ${NRUTAS:-?}"
for i in "${!CHECKS[@]}"; do IFS='|' read -r id tp esp obt <<<"${CHECKS[$i]}"
  st=OK; [ "$esp" = "$obt" ] || st=FAIL
  printf '  %-6s %-18s esperado=%-16s obtenido=%s\n' "$st" "$id" "$esp" "$obt"; done

FALLOS=$(grep -c '"estado":"FAIL"' "$JSON_TMP" || true)
[ -n "$GUARDAR" ] && cp "$JSON_TMP" "$GUARDAR" && echo "guardado: $GUARDAR"
NDIFF=0
if [ -n "$COMPARAR" ] && [ -f "$COMPARAR" ]; then
  DIFFS=$(mktemp)
  python3 - "$COMPARAR" "$JSON_TMP" > "$DIFFS" <<'PY'
import json, sys
a = json.load(open(sys.argv[1])); b = json.load(open(sys.argv[2]))
igual = a.get("openapi_sha256_16") == b.get("openapi_sha256_16")
print("  openapi: %s -> %s => %s" % (a.get("openapi_sha256_16"), b.get("openapi_sha256_16"),
      "IGUAL" if igual else "CAMBIÓ (rutas nuevas/eliminadas)")
      )
if not igual: print("DIFF")
if a.get("rutas_operaciones") != b.get("rutas_operaciones"):
    print("  rutas/ops: %s -> %s" % (a.get("rutas_operaciones"), b.get("rutas_operaciones")))
    print("DIFF")
for k, v in b["checks"].items():
    prev = a["checks"].get(k, {}).get("obtenido")
    if prev is not None and prev != v["obtenido"]:
        print("  %s: %s -> %s" % (k, prev, v["obtenido"]))
        print("DIFF")
PY
  NDIFF=$(grep -c '^DIFF$' "$DIFFS" || true)
  echo "--- diferencias contra la línea base: $NDIFF ---"
  grep -v '^DIFF$' "$DIFFS" || true
  rm -f "$DIFFS"
fi
TOTAL=$((FALLOS + NDIFF))
if [ "$STRICT" = "0" ] && [ "$NDIFF" != "0" ]; then
  TOTAL=$FALLOS
  echo "(--admitir-diferencias: los cambios respecto a la base NO cuentan como fallo)"
fi
echo "fallos propios: $FALLOS | diferencias con la base: $NDIFF | veredicto: $([ "$TOTAL" = "0" ] && echo APROBADO || echo RECHAZADO)"
rm -f "$JSON_TMP" "$BODY"
[ "$TOTAL" = "0" ]
