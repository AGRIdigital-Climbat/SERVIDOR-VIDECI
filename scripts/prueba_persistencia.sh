#!/usr/bin/env bash
# ================================================================
#  prueba_persistencia.sh — verifica qué datos sobreviven a un reinicio
#
#  Crea marcadores PROPIOS, etiquetados, en 6 capas, y tras reiniciar
#  compara todo contra la línea base, que está guardada DENTRO de la BD.
#
#  Uso:
#     bash prueba_persistencia.sh --crear        # antes de reiniciar
#     bash prueba_persistencia.sh --verificar    # después de reiniciar
#     bash prueba_persistencia.sh --estado       # qué hay ahora mismo
#     bash prueba_persistencia.sh --limpiar      # borra TODO lo de esta prueba
#
#  Capas:
#    L1 bd            volumen docker sinagersat_pgdata (filas + PostGIS + pgvector)
#    L2 proyectos     bind mount del host (/home/administrator/proyectos)
#    L3 opencode      volumen docker de /root/.opencode
#    L4 etc           filesystem del contenedor (/etc, entrypoint): se pierde si
#                     se RECREA el contenedor; sobrevive a `docker restart`
#    L5 tmp           /tmp, lo más efímero
#    L6 runtime       qué servicios vuelven solos
#
#  No toca datos de negocio: escribe solo en el esquema `pruebas`.
# ================================================================
set -uo pipefail

BASE="/proyectos/despliegue_sinagersat"
REPO="/proyectos/SINAGERSAT"
ENVF="$REPO/.env"
DIR="$BASE/pruebas/persistencia"
DBU=$(grep -E '^DATABASE_URL=' "$ENVF" 2>/dev/null | cut -d= -f2-)
if [ -z "$DBU" ]; then
    echo "  [!] no hay DATABASE_URL en $ENVF: exportá DBU=postgresql://usuario:clave@127.0.0.1:5432/db_sinagersat"
    exit 1
fi
MAGIC="PERSISTENCIA-SINAGERSAT"
ETIQUETA="DATO DE PRUEBA CREADO POR EL AGENTE OPENCODE - no es informacion de SINAGERSAT"
HOSTN=$(hostname)
PUERTO=$( . "$BASE/sizing.conf" >/dev/null 2>&1; echo "${SINAGERSAT_PROXY_PORT:-8080}" )

sql()  { psql "$DBU" -t -A -F'|' -v ON_ERROR_STOP=1 -c "$1" 2>&1; }
sha()  { [ -f "$1" ] && sha256sum "$1" | cut -c1-16 || echo AUSENTE; }
ok()   { printf '  [OK]   %-22s %s\n' "$1" "$2"; }
bad()  { printf '  [FAIL] %-22s %s\n' "$1" "$2"; }
hdr()  { echo; echo "-- $1 "; }

checkpoint() {
    su postgres -c "psql -At -c 'CHECKPOINT'" >/dev/null 2>&1 && return 0
    sudo -u postgres psql -At -c 'CHECKPOINT' >/dev/null 2>&1 && return 0
    return 1
}

baseline_json() {
    local d p m t f md5 git envf siz sup ngi entr
    d=$(sql "SELECT count(*) FROM shared.departamento")
    p=$(sql "SELECT count(*) FROM shared.provincia")
    m=$(sql "SELECT count(*) FROM shared.municipio")
    t=$(sql "SELECT count(*) FROM information_schema.tables WHERE table_schema IN ('edan','motor_ia','rea','repositorio','rida','shared','sinb','usuarios') AND table_type='BASE TABLE'")
    f=$(sql "SELECT count(*) FROM pg_constraint WHERE contype='f'")
    md5=$(sql "SELECT md5(string_agg(nombre::text, ',' ORDER BY id)) FROM shared.municipio")
    git=$(cd "$REPO" && git rev-parse --short HEAD 2>/dev/null)
    envf=$(sha "$ENVF"); siz=$(sha "$BASE/sizing.conf")
    sup=$(sha /etc/supervisor/conf.d/sinagersat.conf); ngi=$(sha /etc/nginx/sites-available/sinagersat)
    entr=$(sha /usr/local/bin/startup.sh)
    printf '{"deptos":"%s","provincias":"%s","municipios":"%s","tablas":"%s","fks":"%s","md5_municipios":"%s","git_head":"%s","sha_env":"%s","sha_sizing":"%s","sha_supervisor_conf":"%s","sha_nginx_conf":"%s","sha_entrypoint":"%s","contenedor":"%s"}\n' \
      "$d" "$p" "$m" "$t" "$f" "$md5" "$git" "$envf" "$siz" "$sup" "$ngi" "$entr" "$HOSTN"
}

# ---------- L7: registros creados a través de la API ----------
# Lista en pruebas/persistencia/api_creados.json. La contraseña NO se guarda en
# ningún archivo: se pasa con PASS=... o PRUEBA_JWT_PASS=...
API_LISTA="$BASE/pruebas/persistencia/api_creados.json"

verificar_l7() {
    [ -f "$API_LISTA" ] || { echo "  (sin api_creados.json: no hay registros de API que verificar)"; return 0; }
    python3 - "$API_LISTA" "$DBU" "${PASS:-${PRUEBA_JWT_PASS:-}}" "$PUERTO" <<'PYAPI'
import json, sys, subprocess, urllib.request
ruta, dbu, pw, puerto = sys.argv[1:5]
cfg = json.load(open(ruta)); fallo = 0

def psql(q):
    return subprocess.run(["psql", dbu, "-t", "-A", "-F", "|", "-c", q],
                          capture_output=True, text=True).stdout.strip()

print("  origen:", cfg.get("origen_creacion", "?"))
print("  token :", cfg.get("token", "?"))

ed = cfg.get("edan_localidades") or {}
ids = ed.get("ids") or []
if ids:
    ok = [i for i in ids if psql(f"SELECT count(*) FROM edan.edan_localidades WHERE id_edan_localidad={i}") == "1"]
    bien = len(ok) == len(ids)
    print(f"  [{'OK  ' if bien else 'FAIL'}] L7_bd  : {len(ok)}/{len(ids)} localidades de prueba presentes en BD")
    fallo |= 0 if bien else 1
    if pw:
        us = cfg.get("usuario_api", "7051296")
        try:
            body = json.dumps({"usuario": us, "contrasena": pw}).encode()
            req = urllib.request.Request(f"http://127.0.0.1:{puerto}/api/v1/auth/login",
                                         data=body, headers={"Content-Type": "application/json"})
            tok = json.load(urllib.request.urlopen(req, timeout=30))["data"]["access_token"]
            req = urllib.request.Request("http://127.0.0.1:%s%s" % (puerto, ed.get("endpoint_lista")
                                          or "/api/v1/edan/localidades/mis-reportes?limit=200"),
                                          headers={"Authorization": "Bearer " + tok})
            data = json.load(urllib.request.urlopen(req, timeout=40)).get("data") or []
            if isinstance(data, dict):
                data = data.get("items") or data.get("localidades") or []
            vis = [i for i in ids if any(str(r.get("id_edan_localidad")) == str(i) for r in data)]
            bien = len(vis) == len(ids)
            print(f"  [{'OK  ' if bien else 'FAIL'}] L7_api : {len(vis)}/{len(ids)} localidades visibles por API "
                  f"tras login nuevo de {us} (total reportes del usuario: {len(data)})")
            fallo |= 0 if bien else 1
        except Exception as e:
            print(f"  [FAIL] L7_api : no se pudo verificar por API ({type(e).__name__}: {e})")
            fallo = 1
    else:
        print("  [PEND] L7_api : reintentar con PASS=<contraseña> para verificar también la lectura por API")

mot = cfg.get("motoria") or {}
if mot.get("documento_id"):
    n = psql(f"SELECT count(*) FROM motor_ia.documentos WHERE id_documento={mot['documento_id']}")
    c = psql(f"SELECT count(*) FROM motor_ia.chunks WHERE id_documento={mot['documento_id']}")
    e = psql(f"SELECT count(*) FROM motor_ia.chunks WHERE id_documento={mot['documento_id']} AND embedding IS NOT NULL")
    bien = n == "1" and int(c or 0) > 0 and c == e
    print(f"  [{'OK  ' if bien else 'FAIL'}] L7_motoria: documento={n} chunks={c} con_embedding={e}")
    fallo |= 0 if bien else 1

rep = cfg.get("repositorio") or {}
if rep.get("id_documento"):
    n = psql(f"SELECT count(*) FROM repositorio.documentos WHERE id_documento={rep['id_documento']}")
    print(f"  [{'OK  ' if n == '1' else 'FAIL'}] L7_repositorio: documento {rep['id_documento']} presente={n}")
    fallo |= 0 if n == "1" else 1
sys.exit(fallo)
PYAPI
    return $?
}

# ---------- L8: el índice vectorial sigue usándose ----------
verificar_l8() {
    local n plan
    n=$(sql "SELECT count(*) FROM motor_ia.chunks" | tr -d '[:space:]')
    if ! [[ "$n" =~ ^[0-9]+$ ]] || [ "$n" -lt 1 ]; then
        echo "  [N/A]  motor_ia.chunks en 0 filas: nada que verificar"
        return 0
    fi
    plan=$(sql "EXPLAIN SELECT id_chunk FROM motor_ia.chunks
                ORDER BY embedding <=> (SELECT embedding FROM motor_ia.chunks WHERE embedding IS NOT NULL LIMIT 1)
                LIMIT 5")
    if echo "$plan" | grep -q "idx_chunks_embedding"; then
        echo "  [OK]   $n chunks · el ORDER BY vectorial usa idx_chunks_embedding (HNSW)"
    else
        echo "  [FAIL] $n chunks · NO usa el índice HNSW (secuencial):"
        echo "$plan" | sed 's/^/         /'
        return 1
    fi
}

jget() { echo "$1" | python3 -c "import json,sys;print(json.load(sys.stdin).get('$2','?'))" 2>/dev/null || echo "?"; }

crear_bd() {
    local tok="$1" base="$2"
    sql "CREATE SCHEMA IF NOT EXISTS pruebas;
CREATE TABLE IF NOT EXISTS pruebas.marcadores(
  id serial PRIMARY KEY, capa text NOT NULL, ruta text, token text NOT NULL,
  sha256_esperado text, nota text, creado_en timestamptz NOT NULL DEFAULT now(),
  creado_por text NOT NULL DEFAULT 'agente opencode', hostname text NOT NULL);
CREATE TABLE IF NOT EXISTS pruebas.manifiesto(
  token text PRIMARY KEY, creado_en timestamptz NOT NULL DEFAULT now(), datos jsonb NOT NULL);
CREATE TABLE IF NOT EXISTS pruebas.tipos(
  id serial PRIMARY KEY, punto geometry(Point,4326), vec vector(384), extra jsonb);
CREATE TABLE IF NOT EXISTS pruebas.valores(
  id serial PRIMARY KEY, clave text UNIQUE, valor text, creado_en timestamptz DEFAULT now());
DELETE FROM pruebas.marcadores;
DELETE FROM pruebas.tipos;" >/dev/null || { echo "  [!] no se pudo crear el esquema pruebas"; exit 1; }

    sql "INSERT INTO pruebas.marcadores(capa, ruta, token, sha256_esperado, nota, hostname) VALUES
      ('L1_bd', 'pruebas.marcadores + pruebas.valores', '$tok', 'n/a', '$ETIQUETA', '$HOSTN'),
      ('L1_postgis_vector', 'pruebas.tipos', '$tok', 'n/a', 'punto(-68.15,-16.50) La Paz + vector 384D determinista', '$HOSTN');" >/dev/null

    sql "INSERT INTO pruebas.valores(clave, valor) VALUES
      ('canonica', '$MAGIC-$tok'),
      ('nota', '$ETIQUETA')
      ON CONFLICT (clave) DO UPDATE SET valor = EXCLUDED.valor, creado_en = now();" >/dev/null

    sql "INSERT INTO pruebas.tipos(punto, vec, extra)
      VALUES (ST_SetSRID(ST_MakePoint(-68.15,-16.50),4326),
              (SELECT jsonb_agg((i::float/1000))::text::vector FROM generate_series(1,384) i),
              jsonb_build_object('token','$tok','creado_por','opencode','nota','$ETIQUETA'));" >/dev/null

    sql "INSERT INTO pruebas.manifiesto(token, datos) VALUES ('$tok', '$base'::jsonb)
      ON CONFLICT (token) DO UPDATE SET datos = EXCLUDED.datos, creado_en = now();" >/dev/null
}

crear_archivo() {
    local capa="$1" f="$2" tok="$3" com="$4" s
    mkdir -p "$(dirname "$f")"
    { echo "$ETIQUETA"
      echo "capa:     $capa"
      echo "token:    $tok"
      echo "host:     $HOSTN"
      echo "fecha:    $(date -Is)"
      echo "nota:     $com"
      echo "frase:    $MAGIC-$tok"
    } > "$f"
    s=$(sha256sum "$f" | cut -c1-16)
    sql "INSERT INTO pruebas.marcadores(capa, ruta, token, sha256_esperado, nota, hostname)
         VALUES ('$capa','$f','$tok','$s','$com','$HOSTN');" >/dev/null
    printf '  %-16s %-44s %s\n' "$capa" "$f" "$s"
}

crear() {
    local tok base
    tok=$(openssl rand -hex 6 2>/dev/null || date +%s%N | md5sum | cut -c1-12)
    mkdir -p "$DIR"
    hdr "1/4  línea base del estado actual"
    base=$(baseline_json)
    echo "$base" | python3 -m json.tool 2>/dev/null | sed 's/^/  /'
    echo "$base" > "$DIR/baseline_$tok.json"

    hdr "2/4  marcadores en la base de datos (L1)"
    crear_bd "$tok" "$base"
    ok "L1_bd" "esquema pruebas: 2 marcadores + fila PostGIS/pgvector + valores"

    hdr "3/4  marcadores en archivos (L2-L5)"
    crear_archivo L2_proyectos "$DIR/MARCADOR_L2.txt" "$tok" "bind mount del host (persistente)"
    crear_archivo L3_opencode  "/root/.opencode/pruebas/MARCADOR_L3.txt" "$tok" "volumen docker de config de opencode"
    crear_archivo L4_etc       "/etc/sinagersat-prueba/MARCADOR_L4.txt" "$tok" "filesystem del contenedor (se pierde al RECREAR)"
    crear_archivo L5_tmp       "/tmp/MARCADOR_L5_$MAGIC.txt" "$tok" "/tmp (lo mas efimero)"

    hdr "4/4  forzando escritura a disco"
    if checkpoint; then ok "checkpoint" "WAL volcado a disco: la prueba es real, no queda en caché"
    else echo "  (CHECKPOINT no disponible; las filas igual quedaron en el WAL)"; fi

    echo "$tok" > "$DIR/token_actual"
    echo
    echo "TOKEN DE LA PRUEBA: $tok"
    echo "Reiniciá el servidor y después ejecutá:"
    echo "    bash $BASE/scripts/prueba_persistencia.sh --verificar"
}

verificar() {
    local tok base_prev aprobadas=0 total=0
    tok=$(sql "SELECT token FROM pruebas.manifiesto ORDER BY creado_en DESC LIMIT 1")
    if [ -z "${tok:-}" ] || ! echo "$tok" | grep -qE '^[0-9a-f]{8,}$'; then
        echo "no se encontró la prueba en la BD (¿corriste --crear antes de reiniciar?)"; exit 1
    fi
    base_prev=$(sql "SELECT datos::text FROM pruebas.manifiesto WHERE token='$tok'")
    hdr "prueba $tok — creada $(sql "SELECT to_char(creado_en,'YYYY-MM-DD HH24:MI') FROM pruebas.manifiesto WHERE token='$tok'")"
    echo "  contenedor ahora: $HOSTN   uptime: $(awk '{printf "%.0f min", $1/60}' /proc/uptime)   (antes: $(jget "$base_prev" contenedor))"

    comprobar() { total=$((total+1)); if [ "$2" = "0" ]; then aprobadas=$((aprobadas+1)); ok "$1" "$3"; else bad "$1" "$3"; fi; }

    hdr "L1  PostgreSQL (volumen docker)"
    n=$(sql "SELECT count(*) FROM pruebas.marcadores WHERE token='$tok'")
    { [ -n "$n" ] && [ "$n" -ge 2 ]; } 2>/dev/null && c=0 || c=1
    comprobar "L1_marcadores" $c "filas de prueba conservadas: ${n:-0}"
    fr=$(sql "SELECT valor FROM pruebas.valores WHERE clave='canonica'")
    [ "$fr" = "$MAGIC-$tok" ] && c=0 || c=1
    comprobar "L1_texto" $c "frase canónica: ${fr:-AUSENTE}"
    geo=$(sql "SELECT ST_AsText(punto) FROM pruebas.tipos ORDER BY id DESC LIMIT 1")
    dim=$(sql "SELECT vector_dims(vec) FROM pruebas.tipos ORDER BY id DESC LIMIT 1")
    cos=$(sql "SELECT round((1-(vec<=>vec))::numeric,3) FROM pruebas.tipos ORDER BY id DESC LIMIT 1")
    { [ "$geo" = "POINT(-68.15 -16.5)" ] && [ "$dim" = "384" ]; } && c=0 || c=1
    comprobar "L1_postgis+pgvector" $c "geometría=$geo dims=$dim similitud-consigo=$cos"

    hdr "Integridad de los datos reales y de la config"
    nueva=$(baseline_json)
    for k in deptos provincias municipios tablas fks md5_municipios git_head sha_sizing sha_env sha_supervisor_conf sha_nginx_conf sha_entrypoint; do
        a=$(jget "$base_prev" "$k"); b=$(jget "$nueva" "$k")
        [ "$a" = "$b" ] && c=0 || c=1
        comprobar "$k" $c "$b $([ "$c" = 0 ] && echo "(sin cambios)" || echo "≠ antes: $a")"
    done

    hdr "L2-L5  archivos por capa"
    while IFS='|' read -r capa ruta esperado; do
        [ -z "$ruta" ] && continue
        if [ ! -f "$ruta" ]; then
            comprobar "$capa" 1 "$ruta  → AUSENTE"
        else
            s=$(sha "$ruta")
            if [ "$s" = "$esperado" ]; then comprobar "$capa" 0 "$ruta  → idéntico ($s)"
            else comprobar "$capa" 1 "$ruta  → CAMBIÓ ($s vs $esperado)"; fi
        fi
    done < <(sql "SELECT capa||'|'||coalesce(ruta,'')||'|'||coalesce(sha256_esperado,'') FROM pruebas.marcadores WHERE token='$tok' AND capa LIKE 'L%' AND sha256_esperado <> 'n/a';")

    hdr "L7  registros creados a través de la API"
    verificar_l7; r7=$?

    hdr "L8  índice vectorial (HNSW)"
    verificar_l8; r8=$?

    total=$((total+1)); if [ "$r7" = "0" ]; then aprobadas=$((aprobadas+1)); else bad "L7_api" "ver arriba"; fi
    total=$((total+1)); if [ "$r8" = "0" ]; then aprobadas=$((aprobadas+1)); else bad "L8_hnsw" "ver arriba"; fi

    hdr "L6  qué volvió a arrancar solo"
    pg_isready -q 2>/dev/null && c=0 || c=1
    comprobar "postgres" $c "PostgreSQL acepta conexiones"
    r=$(supervisorctl status 2>/dev/null | awk '$2=="RUNNING"' | wc -l | tr -d ' ')
    [ "$r" = "3" ] && c=0 || c=1
    comprobar "supervisor" $c "$r de 3 programas RUNNING"
    hc=$(curl -s -m 20 -o /dev/null -w '%{http_code}' http://127.0.0.1:8080/health 2>/dev/null)
    [ "$hc" = "200" ] && c=0 || c=1
    comprobar "api_por_proxy" $c "http://127.0.0.1:8080/health → ${hc:-sin respuesta}"
    eh=$(curl -s -m 25 http://127.0.0.1:8001/health 2>/dev/null | grep -o '"status":"ok"')
    [ -n "$eh" ] && c=0 || c=1
    comprobar "embeddings" $c "modelo recargado y sirviendo"
    dgeo=$(curl -s -m 25 -o /dev/null -w '%{http_code}' http://127.0.0.1:8080/diagramas/ 2>/dev/null)
    [ "$dgeo" = "200" ] && c=0 || c=1
    comprobar "diagramas" $c "http://127.0.0.1:8080/diagramas/ → ${dgeo:-sin respuesta}"

    hdr "VEREDICTO"
    echo "  $aprobadas de $total comprobaciones correctas"
    echo
    echo "  Cómo interpretarlo:"
    echo "   - L1/L2/L3 OK + L4/L5 OK        -> fue 'docker restart': mismo contenedor, todo el disco sobrevive."
    echo "   - L1/L2/L3 OK + L4/L5 AUSENTES  -> se RECReÓ el contenedor: los volúmenes salvaron BD, código y"
    echo "                                      despliegue; se perdió /etc -> recuperar con"
    echo "                                      bash $BASE/scripts/instalar_config.sh"
    echo "   - L1 AUSENTE                    -> caída real de datos: revisar el volumen sinagersat_pgdata."
    echo "   - md5_municipios distinto       -> datos de negocio alterados: restaurar desde respaldo."
    echo
    echo "  Para borrar los marcadores de prueba:  bash $0 --limpiar"
}

estado() {
    hdr "marcadores en la BD"
    sql "SELECT capa||' | '||coalesce(ruta,'(bd)')||' | token '||left(token,12) FROM pruebas.marcadores ORDER BY id" 2>/dev/null | sed 's/^/  /'
    hdr "contenido de la prueba"
    sql "SELECT 'filas pruebas.tipos: '||count(*) FROM pruebas.tipos" 2>/dev/null | sed 's/^/  /'
    sql "SELECT 'valores: '||count(*) FROM pruebas.valores" 2>/dev/null | sed 's/^/  /'
    sql "SELECT 'manifiestos: '||count(*)||'  último token: '||coalesce(max(token),'-') FROM pruebas.manifiesto" 2>/dev/null | sed 's/^/  /'
    hdr "archivos"
    for f in "$DIR/MARCADOR_L2.txt" /root/.opencode/pruebas/MARCADOR_L3.txt /etc/sinagersat-prueba/MARCADOR_L4.txt /tmp/MARCADOR_L5_*; do
        [ -e "$f" ] && printf '  %-52s %s\n' "$f" "$(sha "$f")" || printf '  %-52s %s\n' "$f" "(no existe)"
    done
}

limpiar() {
    hdr "eliminando todo lo creado por esta prueba"
    sql "DROP SCHEMA IF EXISTS pruebas CASCADE;" >/dev/null 2>&1 && ok "bd" "esquema pruebas eliminado" || bad "bd" "no se pudo eliminar"
    rm -rf "$DIR" /root/.opencode/pruebas /etc/sinagersat-prueba /tmp/MARCADOR_L5_* 2>/dev/null
    ok "archivos" "marcadores L2-L5 borrados"
    echo "  restante: $(sql "SELECT count(*) FROM information_schema.schemata WHERE schema_name='pruebas'") esquema(s) 'pruebas'"
}

case "${1:-}" in
    --crear) crear ;;
    --verificar) verificar ;;
    --estado) estado ;;
    --limpiar) limpiar ;;
    --l7) verificar_l7 ;;
    --l8) verificar_l8 ;;
    *) sed -n '3,26p' "$0" ;;
esac
