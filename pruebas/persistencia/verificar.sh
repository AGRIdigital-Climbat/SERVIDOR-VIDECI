#!/usr/bin/env bash
# verificar.sh — comprueba DESPUÉS del reinicio que los 2 registros de prueba siguen ahí.
# Uso:  PASS='<contraseña de 7051296>' bash verificar.sh
#       (si no pasás PASS, la pide por teclado; no la guardamos en ningún archivo)
set -uo pipefail
TOK="9773f8f0"; IDS=(343714 343715); NOMBRE="PRUEBA-OPENCODE-$TOK"
DBU=$(grep -E '^DATABASE_URL=' /proyectos/SINAGERSAT/.env | cut -d= -f2-)
PASS="${PASS:-}"; [ -z "$PASS" ] && read -rsp "Contraseña de 7051296: " PASS && echo
R=0
echo "=== 1. estado del sistema ==="
echo "  contenedor : $(hostname)   uptime: $(awk '{printf "%.0f min", $1/60}' /proc/uptime)"
pg_isready -q && echo "  postgres   : OK" || { echo "  postgres   : CAÍDO"; R=1; }
n=$(supervisorctl status 2>/dev/null | awk '$2=="RUNNING"' | wc -l | tr -d ' ')
echo "  supervisor : $n/3 programas RUNNING"
for u in /health /docs /diagramas/; do
  echo "  $u → $(curl -s -m 20 -o /dev/null -w '%{http_code}' http://127.0.0.1:8080$u)"
done
echo
echo "=== 2. los datos de prueba, leídos POR API (con login nuevo) ==="
J=$(curl -s -m 25 -X POST http://127.0.0.1:8080/api/v1/auth/login -H 'Content-Type: application/json' \
     -d "{\"usuario\":\"7051296\",\"contrasena\":\"$PASS\"}" | python3 -c 'import json,sys;print(json.load(sys.stdin).get("data",{}).get("access_token",""))' 2>/dev/null)
if [ -z "$J" ]; then echo "  ✘ no se pudo autenticar (¿contraseña?)"; R=1; else
  curl -s -m 30 -H "Authorization: Bearer $J" "http://127.0.0.1:8080/api/v1/edan/localidades/mis-reportes?limit=200" -o /tmp/mis_check.json
  for id in "${IDS[@]}"; do
    linea=$(python3 - "$id" <<'PY'
import json,sys
d=json.load(open("/tmp/mis_check.json")); x=d.get("data")
if isinstance(x,dict): x=x.get("items") or x.get("localidades") or []
m=[r for r in (x or []) if str(r.get("id_edan_localidad"))==sys.argv[1]]
print("OK" if m else "NO")
PY
)
    [ "$linea" = "OK" ] && echo "  ✔ id $id visible por API" || { echo "  ✘ id $id NO aparece por API"; R=1; }
  done
fi
echo
echo "=== 3. los datos de prueba, en la base de datos ==="
for id in "${IDS[@]}"; do
  fila=$(psql "$DBU" -t -A -F' | ' -c "SELECT id_edan_localidad, localidad, id_usuario, total_poblacion_afectada FROM edan.edan_localidades WHERE id_edan_localidad=$id" 2>/dev/null)
  [ -n "$fila" ] && echo "  ✔ $fila" || { echo "  ✘ id $id AUSENTE en la BD"; R=1; }
done
echo
echo "=== 4. que nada más haya cambiado ==="
printf "  edan.edan             = %s (antes: 6)\n"   "$(psql "$DBU" -t -A -c 'SELECT count(*) FROM edan.edan')"
printf "  edan_localidades      = %s (antes: 143)\n" "$(psql "$DBU" -t -A -c 'SELECT count(*) FROM edan.edan_localidades')"
printf "  municipios            = %s (antes: 343)\n" "$(psql "$DBU" -t -A -c 'SELECT count(*) FROM shared.municipio')"
printf "  md5 municipios        = %s\n"              "$(psql "$DBU" -t -A -c "SELECT md5(string_agg(nombre::text,','ORDER BY id)) FROM shared.municipio")"
echo
echo "=== 5. capas que NO son datos (para saber qué tipo de reinicio fue) ==="
for f in /etc/sinagersat-prueba/MARCADOR_L4.txt /tmp/MARCADOR_L5_*; do
  [ -e "$f" ] && echo "  presente : $f" || echo "  perdido  : $f  (normal si el contenedor se recreó)"
done
[ -f /etc/supervisor/conf.d/sinagersat.conf ] && echo "  config Supervisor: presente ($(sha256sum /etc/supervisor/conf.d/sinagersat.conf|cut -c1-16))" \
  || { echo "  config Supervisor: FALTA → recuperar: bash /proyectos/despliegue_sinagersat/scripts/instalar_config.sh"; R=1; }
echo
[ "$R" = "0" ] && echo "VEREDICTO: ✔ LOS DATOS DE PRUEBA PERMANECEN" || echo "VEREDICTO: ✘ hay diferencias, revisar arriba"
exit $R
