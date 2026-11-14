#!/bin/bash
# ================================================================
#  Arranca el servicio de embeddings MotorIA (lo gestiona Supervisor).
#  Escucha SOLO en 127.0.0.1:8001.
#  Workers/hilos: sizing.conf -> SINAGERSAT_EMBEDDINGS_WORKERS / _THREADS
#  Caché del modelo: persistente (NO en /tmp) — ver ESCALADO.md.
# ================================================================
. "$(dirname "${BASH_SOURCE[0]}")/_entorno.sh"

cd "$REPO" || exit 1
export PYTHONUNBUFFERED=1

WORKERS=${SINAGERSAT_EMBEDDINGS_WORKERS:-1}
THREADS=${SINAGERSAT_EMBEDDINGS_THREADS:-1}

# --- caché persistente del modelo ONNX ---
CACHE_REL="$BASE/datos/modelos/fastembed_cache"
CACHE="${SINAGERSAT_MODELS_CACHE:-}"
if [ -z "$CACHE" ] || { [ ! -d "$CACHE" ] && [ -d "$CACHE_REL" ]; }; then
    CACHE="$CACHE_REL"
fi
# fastembed lee FASTEMBED_CACHE_PATH; su default es /tmp/fastembed_cache,
# que se pierde al recrear el contenedor (=> re-descarga de ~241 MB).
export FASTEMBED_CACHE_PATH="$CACHE"
mkdir -p "$FASTEMBED_CACHE_PATH" 2>/dev/null || true

# --- offline si el modelo ya está descargado ---
# Se comprueba que exista un snapshot con archivos (no solo la carpeta),
# para no quedarse offline con un caché incompleto.
MODEL_FOUND=0
for d in "$FASTEMBED_CACHE_PATH"/models--*/snapshots/*; do
    [ -d "$d" ] && [ -n "$(ls -A "$d" 2>/dev/null)" ] && { MODEL_FOUND=1; break; }
done
if [ "$MODEL_FOUND" = "1" ]; then
    export HF_HUB_OFFLINE=1
    FROM_CACHE="sí"
else
    FROM_CACHE="no (se descargará de HuggingFace)"
fi

# --- límites de CPU por proceso (ONNX/BLAS los respetan) ---
export EMBEDDINGS_TORCH_THREADS="$THREADS"
for v in OMP_NUM_THREADS OPENBLAS_NUM_THREADS MKL_NUM_THREADS NUMEXPR_NUM_THREADS VECLIB_MAXIMUM_THREADS; do
    export "$v=$THREADS"
done

echo "[run_embeddings] repo=$REPO venv=$VENV"
echo "[run_embeddings] workers=$WORKERS hilos/worker=$THREADS cache=$FASTEMBED_CACHE_PATH (desde caché: $FROM_CACHE)"

exec "$VENV/bin/uvicorn" services.motoria_embeddings.main:app \
  --host 127.0.0.1 --port 8001 --workers "$WORKERS"
