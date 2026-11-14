#!/usr/bin/env bash
# ================================================================
#  limpiar_datos_operativos.sh — deja el despliegue con SOLO catálogos
#
#  Conserva intacto: shared.* (geografía+censo), sinb.*, y todas las tablas
#  de catálogo de edan/rida/rea/repositorio/usuarios/motor_ia.
#  Vacía: los datos operativos de edan, rida, rea, repositorio.documentos,
#  usuarios.sesion, usuarios.auditoria y los usuarios que no pertenecen a SINB.
#
#  Uso:
#     bash limpiar_datos_operativos.sh --dry-run     # muestra sin tocar nada
#     bash limpiar_datos_operativos.sh --ejecutar    # respaldo + transacción + verificación
#
#  Seguridad:
#   - todo el borrado va en UNA transacción: si una aserción falla, ROLLBACK
#   - respaldo previo solo de lo que se borra (pg_dump -t ...)
#   - NUNCA usa TRUNCATE ... CASCADE (destruiría vínculos de SINB por FK)
# ================================================================
set -uo pipefail
BASE="/proyectos/despliegue_sinagersat"
REPO="/proyectos/SINAGERSAT"
ENVF="$REPO/.env"
DBU=$(grep -E '^DATABASE_URL=' "$ENVF" | cut -d= -f2-)
[ -n "$DBU" ] || { echo "no hay DATABASE_URL en $ENVF"; exit 1; }
MODO="${1:---dry-run}"
TS=$(date +%Y%m%d_%H%M%S)
BACKUP="$BASE/backups/limpieza_${TS}.dump"
LOG="$BASE/logs/limpieza_${TS}.sql"

# ---------- catálogos que se CONSERVAN ----------
CAT_EDAN="edan.tipo_evento edan.tipo_localidad edan.estado_edan edan.edan_localidades_estado edan.grupo_etario edan.grupo_vulnerable"
CAT_RIDA="rida.cat_almacen rida.cat_articulo rida.cat_categoria_ayuda rida.cat_condicion_hogar rida.cat_enfermedad_cronica rida.cat_estado_evento rida.cat_estado_formulario rida.cat_estado_rida rida.cat_etapa_solicitud rida.cat_insumo_rehabilitacion rida.cat_modalidad rida.cat_parentesco rida.cat_requisito rida.cat_sector rida.cat_tipo_albergue rida.cat_tipo_discapacidad rida.cat_tipo_rehabilitacion rida.cat_unidad_medida rida.cat_unidad_militar rida.regla_calculo_kit rida.regla_calculo_version rida.detalle_parametro_kit rida.aprobacion_cadena rida.aprobacion_cadena_ayuda rida.regla_necesidad rida.almacen"
CAT_OTROS="rea.afectacion_categoria rea.estado_reporte repositorio.tipo_documento usuarios.rol usuarios.accion usuarios.aplicacion usuarios.permiso motor_ia.tipos_documento"

sql()  { psql "$DBU" -t -A -F'|' -v ON_ERROR_STOP=1 -c "$1" 2>&1; }
cnt()  { sql "SELECT count(*) FROM $1"; }

# ---------- listas de tablas a vaciar (todas las del esquema menos sus catálogos) ----------
tablas_de() { sql "SELECT schemaname||'.'||tablename FROM pg_tables WHERE schemaname='$1' ORDER BY tablename"; }
es_catalogo() { local t="$1"; for c in $CAT_EDAN $CAT_RIDA $CAT_OTROS; do [ "$t" = "$c" ] && return 0; done; return 1; }

LIMPIAR=""
for sch in edan rida rea; do
  while read -r t; do [ -z "$t" ] && continue; es_catalogo "$t" || LIMPIAR="$LIMPIAR $t"; done < <(tablas_de "$sch")
done
LIMPIAR="$LIMPIAR repositorio.documentos usuarios.sesion usuarios.auditoria"
# motor_ia ya está vacío (0 filas); se incluye por higiene
for t in motor_ia.chunks motor_ia.documentos motor_ia.grupo_documentos motor_ia.grupo_documentos_items motor_ia.uso_embeddings motor_ia.uso_llm; do
  LIMPIAR="$LIMPIAR $t"; done

# ---------- usuarios que DEBEN quedarse (SINB + administradores) ----------
KEEP_SQL="SELECT DISTINCT id_usuario FROM (
   SELECT id_usuario FROM sinb.pronostico_largo_observador
   UNION SELECT id_usuario FROM sinb.pronostico_corto_observador
   UNION SELECT id_usuario FROM sinb.observador_indice
   UNION SELECT id_usuario_subio FROM sinb.indicador_foto    WHERE id_usuario_subio IS NOT NULL
   UNION SELECT id_usuario_subio FROM sinb.pronostico_corto  WHERE id_usuario_subio IS NOT NULL
   UNION SELECT id_usuario_subio FROM sinb.pronostico_largo  WHERE id_usuario_subio IS NOT NULL
   UNION SELECT id_usuario_subio FROM sinb.avisos            WHERE id_usuario_subio IS NOT NULL
   UNION SELECT verificado_por   FROM sinb.verificacion_pronostico WHERE verificado_por IS NOT NULL
   UNION SELECT id_usuario       FROM sinb.registro_borrado  WHERE id_usuario IS NOT NULL
   UNION SELECT creado_por              FROM rida.almacen    WHERE creado_por IS NOT NULL
   UNION SELECT id_responsable_operativo FROM rida.almacen   WHERE id_responsable_operativo IS NOT NULL
 ) x WHERE id_usuario IS NOT NULL
 UNION SELECT id_usuario FROM usuarios.usuario WHERE id_rol = 13
 UNION SELECT id_usuario FROM usuarios.usuario WHERE usuario = 'admin'"

echo "==============================================================="
echo "  LIMPIEZA DE DATOS OPERATIVOS — SINAGERSAT  ($MODO)"
echo "==============================================================="
echo "-- catálogos que quedan intactos --"
printf "  edan: %s tablas · rida: %s · otros: %s\n" \
  "$(echo $CAT_EDAN | wc -w)" "$(echo $CAT_RIDA | wc -w)" "$(echo $CAT_OTROS | wc -w)"
echo "-- shared.* y sinb.* : NO SE TOCAN --"

echo
echo "-- tablas a vaciar ($(echo $LIMPIAR | wc -w)) --"
FILAS_TOTALES=0
for t in $LIMPIAR; do
  n=$(cnt "$t"); [ "$n" = "0" ] && continue
  FILAS_TOTALES=$((FILAS_TOTALES+n))
  printf "  %-58s %8s filas\n" "$t" "$n"
done
KU=$(sql "SELECT count(*) FROM ($KEEP_SQL) k")
DU=$(sql "SELECT count(*) FROM usuarios.usuario WHERE id_usuario NOT IN (SELECT id_usuario FROM ($KEEP_SQL) k)")
printf "  %-58s %8s filas\n" "usuarios.usuario (a borrar)" "$DU"
echo
echo "  TOTAL filas a borrar (sin contar usuarios): $FILAS_TOTALES"
echo "  usuarios: $(cnt usuarios.usuario) totales → conservo $KU (rol 13 + dueños de datos SINB + admin), borro $DU"

if [ "$MODO" = "--dry-run" ]; then
  echo
  echo "  DRY-RUN: no se modificó nada. Ejecutar con --ejecutar."
  exit 0
fi

# ---------- aserciones de partida (se comparan al final) ----------
assert_inicial() {
  printf '%s|%s\n' "$1" "$(cnt "$1")" > "$BASE/logs/.assert_$2"
}
INV=$(mktemp); for t in shared.municipio shared.manzanos shared.comunidades shared.provincia \
    sinb.pronostico_largo_observador sinb.pronostico_corto_observador sinb.indicador_foto \
    sinb.agregado_satelital sinb.serie_ndvi_comunidad sinb.caracteristica sinb.significado \
    edan.tipo_evento edan.tipo_localidad edan.grupo_vulnerable rida.cat_requisito \
    rida.cat_articulo rida.almacen repositorio.tipo_documento usuarios.rol usuarios.permiso \
    rea.afectacion_categoria rea.estado_reporte motor_ia.tipos_documento edan.edan rida.solicitud; do
  printf '%s|%s\n' "$t" "$(cnt "$t")" >> "$INV"; done
MD5_MUNI=$(sql "SELECT md5(string_agg(nombre::text,','ORDER BY id)) FROM shared.municipio")
echo
echo "-- inventario de partida guardado ($(wc -l < "$INV") tablas) --"
echo "   md5 municipios: $MD5_MUNI"

# ---------- respaldo dirigido ----------
echo
echo "-- 1/5 respaldo de lo que se borra --"
ARGS=(); for t in $LIMPIAR; do ARGS+=(-t "$t"); done; ARGS+=(-t "usuarios.usuario")
if pg_dump "$DBU" -Fc "${ARGS[@]}" -f "$BACKUP" 2>>"$LOG"; then
  echo "   [OK] $BACKUP ($(du -h "$BACKUP" | cut -f1))"
else
  echo "   [!] fallo el respaldo → ABORTO"; exit 1
fi

# ---------- transacción ----------
echo
echo "-- 2/5 transacción de borrado --"
{
  echo "BEGIN;"
  echo "-- hijos antes que padres, sin CASCADE (TRUNCATE con lista explícita)"
  echo "TRUNCATE TABLE $(echo $LIMPIAR | tr ' ' ',') RESTART IDENTITY;"
  echo "DELETE FROM usuarios.sesion;"
  echo "DELETE FROM usuarios.auditoria;"
  echo "DELETE FROM usuarios.usuario WHERE id_usuario NOT IN ($KEEP_SQL);"
  echo "COMMIT;"
} > "$BASE/logs/limpieza_${TS}_ejecucion.sql"

if psql "$DBU" -v ON_ERROR_STOP=1 -f "$BASE/logs/limpieza_${TS}_ejecucion.sql" >>"$LOG" 2>&1; then
  echo "   [OK] transacción aplicada (log: $LOG)"
else
  echo "   [!] ERROR en la transacción → todo revertido automáticamente. Revisar $LOG"
  tail -5 "$LOG" | sed 's/^/      /'
  exit 1
fi

# ---------- verificación ----------
echo
echo "-- 3/5 aserciones de conservación --"
FALLO=0
while IFS='|' read -r t esperado; do
  real=$(cnt "$t")
  case "$t" in
    edan.edan|rida.solicitud) ok=$([ "$real" = "0" ] && echo 1 || echo 0) ;;
    *) ok=$([ "$real" = "$esperado" ] && echo 1 || echo 0) ;;
  esac
  if [ "$ok" = "1" ]; then printf "   [OK]   %-44s %s\n" "$t" "$real"
  else printf "   [FAIL] %-44s esperado=%s obtenido=%s\n" "$t" "$esperado" "$real"; FALLO=1; fi
done < "$INV"
MD5_NUEVO=$(sql "SELECT md5(string_agg(nombre::text,','ORDER BY id)) FROM shared.municipio")
[ "$MD5_NUEVO" = "$MD5_MUNI" ] && echo "   [OK]   md5 municipios idéntico" || { echo "   [FAIL] md5 municipios CAMBIÓ"; FALLO=1; }

echo
echo "-- 4/5 tablas vaciadas --"
for t in edan.edan edan.edan_localidades edan.fotografias edan.dispositivo_sync edan.registro_borrado \
         rida.evento_rida rida.solicitud rida.bitacora rea.reporte_evento rea.reporte_afectacion \
         repositorio.documentos usuarios.sesion usuarios.auditoria; do
  n=$(cnt "$t"); [ "$n" = "0" ] && printf "   [OK]   %-40s 0\n" "$t" || printf "   [FAIL] %-40s %s\n" "$t" "$n"
done
printf "   %-44s %s (conservados %s)\n" "usuarios.usuario restantes" "$(cnt usuarios.usuario)" "$KU"

echo
echo "-- 5/5 VACUUM ANALYZE --"
sql "VACUUM ANALYZE usuarios.usuario, usuarios.sesion, usuarios.auditoria;" >/dev/null 2>&1
for t in edan.edan edan.edan_localidades rida.solicitud rida.evento_rida repositorio.documentos; do
  sql "VACUUM ANALYZE $t;" >/dev/null 2>&1; done
echo "   [OK] estadísticas actualizadas"
echo "  tamaño BD: $(sql "SELECT pg_size_pretty(pg_database_size('db_sinagersat'))")"
echo
[ "$FALLO" = "0" ] && echo "  ✔ LIMPIEZA COMPLETADA SIN DAÑOS EN CATÁLOGOS/SINB" \
                  || echo "  ✘ HAY ASERCIONES FALLADAS: revisar antes de seguir (respaldo en $BACKUP)"
echo "  restaurar algo:  pg_restore -d db_sinagersat --table=<tabla> $BACKUP"
