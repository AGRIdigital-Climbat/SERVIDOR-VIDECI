#!/bin/bash
# ================================================================
#  SINAGERSAT - ARRANQUE TRAS REINICIO DEL CONTENEDOR (sin systemd)
#  Uso: bash scripts/arrancar_todo.sh
#  (si el contenedor tiene como entrypoint /usr/local/bin/startup.sh,
#   este script NO hace falta; sirve para reinicios manuales o para
#   terminar de preparar un servidor recién clonado)
# ================================================================
set -e
BASE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "== 1. Configuración del sistema (Supervisor) =="
# En un servidor clonado, /etc no trae nuestros archivos: se regeneran.
bash "$BASE/scripts/instalar_config.sh" >/dev/null 2>&1 \
    && echo "  [OK] config instalada" \
    || echo "  [!] revisar: bash $BASE/scripts/instalar_config.sh"

echo "== 1b. Parches locales del código =="
bash "$BASE/scripts/aplicar_parches.sh" --check 2>/dev/null | tail -3

echo "== 2. PostgreSQL =="
pg_ctlcluster 16 main start 2>/dev/null || service postgresql start 2>/dev/null || true
sleep 2
pg_isready >/dev/null 2>&1 && echo "  [OK] PostgreSQL listo" || echo "  [!] PostgreSQL no responde"

echo "== 3. Supervisor =="
if supervisorctl status >/dev/null 2>&1; then
    echo "  [OK] supervisord ya corriendo"
else
    supervisord -c /etc/supervisor/supervisord.conf
    sleep 2
fi
supervisorctl reread >/dev/null
supervisorctl update >/dev/null
supervisorctl status

echo
echo "== 4. Comprobación por el puerto público =="
. "$BASE/sizing.conf"
P=${SINAGERSAT_PROXY_PORT:-8080}
for u in /health /docs /diagramas/; do
    printf "  http://127.0.0.1:%s%-14s -> %s\n" "$P" "$u" \
        "$(curl -s -m 25 -o /dev/null -w '%{http_code}' "http://127.0.0.1:$P$u")"
done
