#!/bin/bash
# startup.sh — proceso principal del contenedor plataforma-sinagersat
# Persistente (vive en el bind mount). Instala la config de Supervisor desde
# la plantilla del despliegue y luego levanta servicios.
#   1. Instala /etc/supervisor/conf.d/sinagersat.conf desde template (persistente)
#   2. PostgreSQL 16
#   3. Supervisor (API/embeddings/proxy según template) en foreground = PID 1
set -e

BASE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TPL="$BASE/config/supervisor-sinagersat.template"
DEST="/etc/supervisor/conf.d/sinagersat.conf"
SIZING="$BASE/sizing.conf"

# Resolver REPO (misma lógica que instalar_config.sh/_entorno.sh)
REPO="${SINAGERSAT_REPO_DIR:-}"
if [ -z "$REPO" ] && [ -f "$SIZING" ]; then
    REPO=$( . "$SIZING" >/dev/null 2>&1; echo "${SINAGERSAT_REPO_DIR:-}" )
fi
REPO="${REPO:-/proyectos/SINAGERSAT}"

# 1) Instalar config de supervisor desde plantilla persistente (idempotente)
if [ -f "$TPL" ]; then
    mkdir -p /etc/supervisor/conf.d "$BASE/logs"
    TMP="$(mktemp)"
    sed -e "s|__BASE__|$BASE|g" -e "s|__REPO__|$REPO|g" "$TPL" > "$TMP"
    if [ ! -f "$DEST" ] || ! diff -q "$DEST" "$TMP" >/dev/null 2>&1; then
        [ -f "$DEST" ] && cp -a "$DEST" "$DEST.bak.$(date +%Y%m%d-%H%M%S)" || true
        install -m 0644 "$TMP" "$DEST"
        echo "[startup] supervisor conf instalada desde plantilla"
    else
        echo "[startup] supervisor conf ya actualizada"
    fi
    rm -f "$TMP"
else
    echo "[startup] AVISO: no existe plantilla $TPL (se usa la conf existente)"
fi

# 2) PostgreSQL
echo "[startup] iniciando PostgreSQL..."
service postgresql start
pg_isready -h /var/run/postgresql -q || { echo "[startup] postgres no está listo"; exit 1; }

# 3) Supervisor en foreground
echo "[startup] delegando en supervisord (API/embeddings/proxy)..."
exec /usr/bin/supervisord -c /etc/supervisor/supervisord.conf --nodaemon
