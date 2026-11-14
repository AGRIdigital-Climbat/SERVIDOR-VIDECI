#!/bin/bash
# ================================================================
#  SINAGERSAT - INSTALAR CONFIG DE SUPERVISOR Y ARRANCAR PROCESOS
#  Uso: bash scripts/20_instalar_supervisor.sh
# ================================================================
set -e

BASE="/proyectos/despliegue_sinagersat"
CONF_SRC="$BASE/config/sinagersat-supervisor.conf"
CONF_DST="/etc/supervisor/conf.d/sinagersat.conf"

ok()   { echo "  [OK] $1"; }
warn() { echo "  [!]  $1"; }
fail() { echo "  [ERROR] $1"; exit 1; }

command -v supervisord >/dev/null || fail "supervisor no está instalado"
mkdir -p "$BASE/logs"
chmod +x "$BASE/scripts/"*.sh

install -m 644 "$CONF_SRC" "$CONF_DST"
ok "Config copiada a $CONF_DST"

# Verificar que el supervisord.conf principal incluye conf.d
grep -qE "^[[:space:]]*files[[:space:]]*=.*conf\.d" /etc/supervisor/supervisord.conf \
    || warn "Revisa 'files = /etc/supervisor/conf.d/*.conf' en /etc/supervisor/supervisord.conf"

if supervisorctl status >/dev/null 2>&1; then
    ok "supervisord ya está corriendo"
else
    supervisord -c /etc/supervisor/supervisord.conf
    sleep 2
    ok "supervisord iniciado"
fi

supervisorctl reread
supervisorctl update

echo ""
echo "  Esperando arranque (puede tardar por carga de modelos)..."
for i in $(seq 1 45); do
    if supervisorctl status "sinagersat:sinagersat-api" 2>/dev/null | grep -q RUNNING; then break; fi
    sleep 2
done

echo ""
supervisorctl status
echo ""
