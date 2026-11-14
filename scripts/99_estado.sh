#!/bin/bash
# ================================================================
#  SINAGERSAT - ESTADO GENERAL DEL DESPLIEGUE
#  Uso: bash scripts/99_estado.sh
#  (lectura sola: no arranca ni detiene nada)
# ================================================================
BASE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
. "$BASE/scripts/_entorno.sh"

echo ""
echo "================ ESTADO SINAGERSAT ================"
echo "-- Configuración activa (sizing.conf) --"
echo "  API workers.......: ${SINAGERSAT_API_WORKERS:-2}   (límite conc.: ${SINAGERSAT_API_LIMIT_CONCURRENCY:-0})"
echo "  Embeddings workers: ${SINAGERSAT_EMBEDDINGS_WORKERS:-1}   hilos/worker: ${SINAGERSAT_EMBEDDINGS_THREADS:-1}"
echo "  Puertos.............: API ${SINAGERSAT_API_PORT:-8000} | embeddings 8001 | proxy ${SINAGERSAT_PROXY_PORT:-8080}"
echo "  Caché de modelos....: ${SINAGERSAT_MODELS_CACHE:-$BASE/datos/modelos/fastembed_cache}"
echo "  Repo / venv.........: $REPO | $VENV"

echo ""
echo "-- Procesos reales --"
supervisorctl status 2>/dev/null || echo "  supervisord no corriendo"
NW=0
API_PID=$(ps -eo pid,args 2>/dev/null | awk '/venv\/bin\/uvicorn api\.main/ {print $1; exit}')
if [ -n "${API_PID:-}" ]; then
    NW=$(ps --ppid "$API_PID" -o args= 2>/dev/null | grep -c "spawn_main")
fi
echo "  workers de API hijos del master ($API_PID): $NW"
ps -eo args 2>/dev/null | awk '/venv\/bin\/uvicorn/ {print "  cmd:" $0}' | sed 's|/proyectos/SINAGERSAT/venv/bin/||g' | cut -c1-150
ps -eo pid,rss,args 2>/dev/null | grep -E "[u]vicorn (api.main|services.motoria)" | \
    awk '{printf "  pid %-6s rss %6.0f MB  %s %s %s %s %s %s\n", $1, $2/1024, $3, $4, $5, $6, $7, $8}'
echo "  nginx workers: $(pgrep -c -f 'nginx: worker' 2>/dev/null || echo 0)"

echo ""
echo "-- Escucha --"
if command -v ss >/dev/null 2>&1; then
    ss -ltn 2>/dev/null | awk 'NR>1{print "  "$4}' | grep -E ":(5432|8000|8001|8080)$" || echo "  (sin puertos esperados)"
fi

echo ""
echo "-- Endpoints --"
P=${SINAGERSAT_PROXY_PORT:-8080}
for u in /health /docs /diagramas/; do
    printf "  proxy  http://127.0.0.1:%s%-12s -> %s\n" "$P" "$u" \
        "$(curl -s -m 8 -o /dev/null -w '%{http_code}' "http://127.0.0.1:$P$u" 2>/dev/null)"
done
printf "  api    http://127.0.0.1:%s/health    -> %s\n" "${SINAGERSAT_API_PORT:-8000}" \
    "$(curl -s -m 8 -o /dev/null -w '%{http_code}' "http://127.0.0.1:${SINAGERSAT_API_PORT:-8000}/health" 2>/dev/null)"
printf "  embed  http://127.0.0.1:8001/health  -> %s  %s\n" \
    "$(curl -s -m 8 http://127.0.0.1:8001/health 2>/dev/null)" ""

echo ""
echo "-- Modelo de embeddings --"
CACHE="${SINAGERSAT_MODELS_CACHE:-$BASE/datos/modelos/fastembed_cache}"
if [ -d "$CACHE" ]; then
    echo "  caché: $CACHE ($(du -sh "$CACHE" 2>/dev/null | cut -f1))"
    ls -d "$CACHE"/models--*/snapshots/* >/dev/null 2>&1 \
        && echo "  modelo en disco: sí (arranque offline)" \
        || echo "  modelo en disco: NO (se descargará al arrancar embeddings)"
else
    echo "  caché: $CACHE NO EXISTE"
fi
TOK=$(grep -E '^EMBEDDINGS_API_KEY=' "$REPO/.env" 2>/dev/null | cut -d= -f2-)
[ -n "$TOK" ] && curl -s -m 30 -o /dev/null \
    -w "  1 embedding: HTTP %{http_code} en %{time_total}s\n" \
    -X POST http://127.0.0.1:8001/v1/embeddings -H "Authorization: Bearer $TOK" \
    -H 'Content-Type: application/json' \
    -d '{"model":"sentence-transformers/paraphrase-multilingual-MiniLM-L12-v2","input":["estado"]}' 2>/dev/null

echo ""
echo "-- Base de datos --"
pg_isready -q 2>/dev/null && echo "  postgres: listo" || echo "  postgres: no responde"
SQL="SELECT 'esquemas='||count(*) FROM information_schema.schemata
     WHERE schema_name IN ('edan','motor_ia','rea','repositorio','rida','shared','sinb','usuarios');"
DBU=$(grep -E '^DATABASE_URL=' "$REPO/.env" 2>/dev/null | cut -d= -f2-)
if [ -n "$DBU" ]; then
    psql "$DBU" -t -A -c "$SQL" 2>/dev/null | sed 's/^/  /'
    psql "$DBU" -t -A -c "SELECT 'tablas='||count(*) FROM information_schema.tables
        WHERE table_schema IN ('edan','motor_ia','rea','repositorio','rida','shared','sinb','usuarios')
          AND table_type='BASE TABLE';" 2>/dev/null | sed 's/^/  /'
    psql "$DBU" -t -A -c "SELECT 'RAG: documentos='||count(*) FROM motor_ia.documentos;" 2>/dev/null | sed 's/^/  /'
    psql "$DBU" -t -A -c "SELECT 'RAG: chunks='||count(*)||' (con embedding='||count(embedding)||')' FROM motor_ia.chunks;" 2>/dev/null | sed 's/^/  /'
    psql "$DBU" -t -A -c "SELECT 'conexiones='||count(*) FROM pg_stat_activity;" 2>/dev/null | sed 's/^/  /'
else
    echo "  (no hay DATABASE_URL en $REPO/.env)"
fi

echo ""
echo "-- Recursos --"
if [ -r /sys/fs/cgroup/memory.max ]; then
    awk -v m="$(cat /sys/fs/cgroup/memory.max)" -v c="$(cat /sys/fs/cgroup/memory.current 2>/dev/null || echo 0)" \
        -v p="$(cat /sys/fs/cgroup/memory.peak 2>/dev/null || echo 0)" \
        'BEGIN{printf "  cgroup RAM: %.2f / %.2f GiB (pico %.2f)\n", c/1073741824, m/1073741824, p/1073741824}'
    grep -E '^(anon|file) ' /sys/fs/cgroup/memory.stat 2>/dev/null | \
        awk '{printf "  %-6s: %.2f GiB\n", $1, $2/1073741824}'
    echo "  eventos: $(tr '\n' ' ' < /sys/fs/cgroup/memory.events 2>/dev/null)"
    echo "  presión: $(head -1 /proc/pressure/memory 2>/dev/null)"
fi
echo "  hosts  : $(free -h | awk '/Mem:/{print $2" total (host)"}')"
echo "  vCPU   : $(nproc)"
df -h "$BASE" 2>/dev/null | awk 'NR==2{printf "  disco  : %s usados de %s (%s) en %s\n", $3, $2, $5, $6}'
echo "  uptime : $(uptime | sed 's/.*up /up /')"

echo ""
echo "-- 502 recientes en el proxy (últimas 24 h) --"
if [ -r /var/log/nginx/sinagersat.access.log ]; then
    N=$(tail -n 5000 /var/log/nginx/sinagersat.access.log | grep -cE ' 50[234] ')
    echo "  $N peticiones con 502/503/504 en las últimas 5000 líneas"
fi

echo ""
echo "-- Siguiente paso si cambiaste sizing.conf --"
echo "  supervisorctl restart sinagersat:sinagersat-api sinagersat:motoria-embeddings"
echo "  calcular para otra máquina: bash scripts/calcular_sizing.sh --sim <GiB> <vCPU>"
echo "==================================================="
echo ""
