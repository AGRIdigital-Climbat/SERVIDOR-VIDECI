#!/bin/bash
# ================================================================
#  SINAGERSAT - ENDURECER POSTGRESQL (solo acceso local)
#  - listen_addresses = 'localhost'
#  - pg_hba.conf sin reglas 0.0.0.0/0 ni ::/0
#  - password_encryption = scram-sha-256
#  - timezone America/La_Paz
#  Uso: bash scripts/10_endurecer_postgres.sh
# ================================================================
set -e

PG_VER="${PG_VER:-16}"
CONF_DIR="/etc/postgresql/$PG_VER/main"
CONF="$CONF_DIR/postgresql.conf"
HBA="$CONF_DIR/pg_hba.conf"

ok()   { echo "  [OK] $1"; }
warn() { echo "  [!]  $1"; }
fail() { echo "  [ERROR] $1"; exit 1; }

[ -d "$CONF_DIR" ] || fail "No existe $CONF_DIR (¿PostgreSQL $PG_VER instalado?)"

echo ""
echo "== Endureciendo PostgreSQL $PG_VER (solo local) =="

cp -a "$CONF" "$CONF.bak.$(date +%Y%m%d_%H%M%S)"
cp -a "$HBA"  "$HBA.bak.$(date +%Y%m%d_%H%M%S)"

# listen_addresses = 'localhost'
if grep -qE "^[#[:space:]]*listen_addresses[[:space:]]*=" "$CONF"; then
    sed -i -E "s|^[#[:space:]]*listen_addresses[[:space:]]*=.*|listen_addresses = 'localhost'|" "$CONF"
else
    echo "listen_addresses = 'localhost'" >> "$CONF"
fi
ok "listen_addresses = 'localhost'"

# password_encryption
if grep -qE "^[#[:space:]]*password_encryption[[:space:]]*=" "$CONF"; then
    sed -i -E "s|^[#[:space:]]*password_encryption[[:space:]]*=.*|password_encryption = scram-sha-256|" "$CONF"
else
    echo "password_encryption = scram-sha-256" >> "$CONF"
fi
ok "password_encryption = scram-sha-256"

# timezone
if grep -qE "^[#[:space:]]*timezone[[:space:]]*=" "$CONF"; then
    sed -i -E "s|^[#[:space:]]*timezone[[:space:]]*=.*|timezone = 'America/La_Paz'|" "$CONF"
else
    echo "timezone = 'America/La_Paz'" >> "$CONF"
fi
ok "timezone = 'America/La_Paz'"

# Quitar cualquier regla de acceso remoto abierto
sed -i -E '/^[[:space:]]*host[[:space:]]+all[[:space:]]+all[[:space:]]+(0\.0\.0\.0\/0|::\/0)/s/^/# DESHABILITADO: /' "$HBA"
ok "Reglas 0.0.0.0/0 y ::/0 deshabilitadas en pg_hba.conf"

# Garantizar reglas locales
grep -qE "^[[:space:]]*local[[:space:]]+all[[:space:]]+all[[:space:]]+peer" "$HBA" || \
    echo "local   all   all   peer" >> "$HBA"
grep -qE "^[[:space:]]*host[[:space:]]+all[[:space:]]+all[[:space:]]+127\.0\.0\.1\/32" "$HBA" || \
    echo "host    all   all   127.0.0.1/32   scram-sha-256" >> "$HBA"
grep -qE "^[[:space:]]*host[[:space:]]+all[[:space:]]+all[[:space:]]+::1\/128" "$HBA" || \
    echo "host    all   all   ::1/128        scram-sha-256" >> "$HBA"
ok "Reglas locales (peer / 127.0.0.1 / ::1) aseguradas"

echo ""
echo "  pg_hba.conf efectivo (sin comentarios):"
grep -vE "^\s*#|^\s*$" "$HBA" | sed 's/^/    /'

echo ""
echo "== Reiniciando PostgreSQL (sin systemd) =="
pg_ctlcluster "$PG_VER" main restart 2>/dev/null || pg_ctlcluster "$PG_VER" main start
sleep 2
pg_isready -q && ok "PostgreSQL escuchando" || fail "PostgreSQL no responde"

echo ""
echo "  Puertos en escucha (5432):"
ss -ltnp 2>/dev/null | grep 5432 | sed 's/^/    /' || true
echo ""
