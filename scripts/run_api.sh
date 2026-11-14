#!/bin/bash
# ================================================================
#  Arranca la API SINAGERSAT (lo gestiona Supervisor).
#  Workers: sizing.conf  ->  SINAGERSAT_API_WORKERS
# ================================================================
. "$(dirname "${BASH_SOURCE[0]}")/_entorno.sh"

cd "$REPO" || exit 1
export PYTHONUNBUFFERED=1

WORKERS=${SINAGERSAT_API_WORKERS:-2}
LIMIT=${SINAGERSAT_API_LIMIT_CONCURRENCY:-0}
API_PORT=${SINAGERSAT_API_PORT:-8000}
ARGS=(api.main:app --host 0.0.0.0 --port "$API_PORT" --workers "$WORKERS")
[ "$LIMIT" != "0" ] && ARGS+=(--limit-concurrency "$LIMIT")

MEM=$(awk -v b="$(cat /sys/fs/cgroup/memory.max 2>/dev/null || echo 0)" 'BEGIN{printf "%.2fGiB", b/1073741824}')
echo "[run_api] base=$BASE repo=$REPO venv=$VENV"
echo "[run_api] workers=$WORKERS limit-concurrency=$LIMIT ram_limit=$MEM vcpu=$(nproc)"

exec "$VENV/bin/uvicorn" "${ARGS[@]}"
