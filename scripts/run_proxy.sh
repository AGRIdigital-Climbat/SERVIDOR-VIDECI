#!/bin/bash
# ================================================================
#  Arranca el proxy público (Nginx) de SINAGERSAT (lo gestiona Supervisor).
#
#  1. Genera /etc/nginx/sites-available/sinagersat desde la plantilla del
#     despliegue, aplicando los valores de sizing.conf.
#  2. Espera a que la API responda antes de abrir el puerto
#     (evita los 502 de los primeros segundos tras un reinicio).
#  3. Exec nginx en foreground.
# ================================================================
. "$(dirname "${BASH_SOURCE[0]}")/_entorno.sh"

TPL="$BASE/config/nginx-sinagersat.template"
CONF="/etc/nginx/sites-available/sinagersat"
ENABLED="/etc/nginx/sites-enabled/sinagersat"

PORT=${SINAGERSAT_PROXY_PORT:-8080}
API_PORT=${SINAGERSAT_API_PORT:-8000}
TIMEOUT=${SINAGERSAT_PROXY_TIMEOUT:-300}
MAXBODY=${SINAGERSAT_CLIENT_MAX_BODY:-200m}
DIAGRAMAS_REL="$BASE/diagramas"
DIAGRAMAS="${SINAGERSAT_DIAGRAMAS_DIR:-$DIAGRAMAS_REL}"
if [ ! -d "$DIAGRAMAS" ] && [ -d "$DIAGRAMAS_REL" ]; then DIAGRAMAS="$DIAGRAMAS_REL"; fi
WAIT=${SINAGERSAT_PROXY_WAIT:-180}

command -v nginx >/dev/null 2>&1 || { echo "[run_proxy] nginx NO instalado (apt-get install -y nginx)"; exit 1; }

# ---------- 1. render de la plantilla ----------
[ -f "$TPL" ] || { echo "[run_proxy] falta la plantilla $TPL"; exit 1; }

sed -e "s|__LISTEN_PORT__|$PORT|g" \
    -e "s|__API_PORT__|$API_PORT|g" \
    -e "s|__PROXY_TIMEOUT__|$TIMEOUT|g" \
    -e "s|__CLIENT_MAX_BODY__|$MAXBODY|g" \
    -e "s|__DIAGRAMAS_DIR__|$DIAGRAMAS|g" \
    "$TPL" > "$CONF.new"

if ! diff -q "$CONF" "$CONF.new" >/dev/null 2>&1; then
    [ -f "$CONF" ] && cp -a "$CONF" "$CONF.bak.$(date +%Y%m%d-%H%M%S)"
    mv "$CONF.new" "$CONF"
    echo "[run_proxy] config regenerada (puerto=$PORT api=$API_PORT timeout=${TIMEOUT}s body=$MAXBODY)"
else
    rm -f "$CONF.new"
    echo "[run_proxy] config ya actualizada (puerto=$PORT)"
fi

mkdir -p /etc/nginx/sites-enabled
ln -sf "$CONF" "$ENABLED"
rm -f /etc/nginx/sites-enabled/default

if ! nginx -t >/tmp/nginx_test.log 2>&1; then
    echo "[run_proxy] nginx -t FALLÓ:"; cat /tmp/nginx_test.log
    exit 1
fi

# ---------- 2. esperar a la API ----------
# Se usa el retry de curl (no un bucle con sleep) para que las señales de
# parada de Supervisor no interrumpan hijos colgados ni ensucien el log.
if [ "$WAIT" != "0" ]; then
    echo "[run_proxy] esperando a la API en 127.0.0.1:$API_PORT (máx ${WAIT}s)"
    if curl -fsS -o /dev/null --retry "$WAIT" --retry-delay 1 --retry-max-time "$WAIT" \
              --retry-connrefused --connect-timeout 2 --max-time 5 \
              "http://127.0.0.1:$API_PORT/health"; then
        echo "[run_proxy] API lista: abriendo el puerto $PORT"
    else
        echo "[run_proxy] AVISO: la API no respondió en ${WAIT}s; se abre el puerto igualmente" \
             "(los primeros requests pueden dar 502 hasta que arranque)"
    fi
fi

# ---------- 3. nginx en foreground ----------
exec /usr/sbin/nginx -g "daemon off;"
