#!/usr/bin/env python3
"""verificar_post_reinicio.py — compara el estado actual de la BD con la huella
guardada antes del reinicio, y verifica servicios y capas de almacenamiento.

Uso:   python3 verificar_post_reinicio.py [--huella <archivo.json>]
Salida: tabla OK/FAIL + veredicto.  Código 0 si todo coincide, 1 si hay deriva.
"""
import json, os, re, subprocess, sys, datetime

BASE = "/proyectos/despliegue_sinagersat"
REPO = "/proyectos/SINAGERSAT"
ENVF = os.path.join(REPO, ".env")
HUELLA = os.path.join(BASE, "registros", "huella_20261114_post-limpieza.json")
if "--huella" in sys.argv:
    HUELLA = sys.argv[sys.argv.index("--huella") + 1]

def env(k, d=""):
    try:
        for line in open(ENVF):
            if line.startswith(k + "="):
                return line.split("=", 1)[1].strip()
    except OSError:
        pass
    return d

DBU = env("DATABASE_URL")
PORT = env("SINAGERSAT_PROXY_PORT", "") or "8080"
if not PORT.strip().isdigit():
    PORT = "8080"
try:
    sizing = open(os.path.join(BASE, "sizing.conf")).read()
    m = re.search(r'SINAGERSAT_PROXY_PORT:=?(\d+)', sizing)
    if m: PORT = m.group(1)
except OSError:
    pass

def psql(q):
    r = subprocess.run(["psql", DBU, "-t", "-A", "-F", "|", "-v", "ON_ERROR_STOP=0", "-c", q],
                       capture_output=True, text=True)
    if r.returncode != 0:
        return None, r.stderr.strip().splitlines()[0] if r.stderr.strip() else "error"
    return r.stdout.strip(), None

def counts(tables):
    """Un solo viaje a la BD para todas las tablas pedidas."""
    if not tables:
        return {}
    parts = [f"SELECT '{t}', count(*) FROM {t}" for t in tables]
    out, err = psql(" UNION ALL ".join(parts))
    if out is None:
        print("  fallo la consulta de conteos:", err)
        return {}
    res = {}
    for line in out.splitlines():
        if "|" in line:
            k, v = line.rsplit("|", 1)
            try:
                res[k.strip()] = int(v)
            except ValueError:
                res[k.strip()] = v.strip()
    return res

H = json.load(open(HUELLA))
fails, checks = 0, 0
def chk(nombre, esperado, obtenido, nota=""):
    global fails, checks
    checks += 1
    ok = (esperado == obtenido) or (str(esperado) == str(obtenido))
    if not ok:
        fails += 1
    print(f"  [{'OK  ' if ok else 'FAIL'}] {nombre:38} esperado={esperado}  obtenido={obtenido}{'  ' + nota if nota else ''}")

print("=" * 66)
print("  VERIFICACIÓN POST-REINICIO  (huella:", os.path.basename(HUELLA) + ")")
print("=" * 66)

print("\n-- BD accesible --")
out, err = psql("SELECT pg_is_in_recovery()")
if out is None:
    print("  [FAIL] no se puede consultar la BD:", err); sys.exit(1)
print("  [OK  ] PostgreSQL responde")
o, _ = psql("SELECT pg_postmaster_start_time()::text")
print("         iniciado:", o)

print("\n-- 1. lo que quedó vaciado debe SEGUIR vacío --")
c = counts(sorted(H["cero"]))
for t, exp in sorted(H["cero"].items()):
    chk(t, exp, c.get(t, "?"))

print("\n-- 2. catálogos, geografía y SINB no se mueven --")
c2 = counts(sorted(H["exacto"]))
for t, exp in sorted(H["exacto"].items()):
    chk(t, exp, c2.get(t, "?"))

print("\n-- 3. huellas de contenido (detectan cambios invisibles al conteo) --")
o, _ = psql("SELECT md5(string_agg(usuario::text,','ORDER BY id_usuario)) FROM usuarios.usuario")
chk("md5 lista de usuarios", H["md5"]["usuarios.usuario"], o)
o, _ = psql("SELECT md5(string_agg(nombre::text,','ORDER BY id)) FROM shared.municipio")
chk("md5 municipios", H["md5"]["shared.municipio"], o)

print("\n-- 4. estructura --")
o, _ = psql("SELECT count(*) FROM pg_indexes WHERE indexname='idx_chunks_embedding'")
chk("índice HNSW motor_ia", 1, o)
o, _ = psql("SELECT string_agg(extname||' '||extversion, ', ' ORDER BY extname) FROM pg_extension WHERE extname IN ('postgis','vector','pg_trgm')")
chk("extensiones", H["estructura"]["extensiones"], o)
o, _ = psql("SELECT last_value FROM edan.edan_localidades_id_edan_localidad_seq")
chk("secuencia edan_localidades", H["estructura"]["secuencia_edan_localidades"], o,
    "(sube si alguien creó registros después del reinicio)")
o, _ = psql("SELECT string_agg(id_rol||':'||n, ' ' ORDER BY id_rol) FROM (SELECT id_rol, count(*) n FROM usuarios.usuario GROUP BY 1) x")
def como_mapa(txt):
    d = {}
    for tok in (txt or "").replace(",", " ").split():
        if ":" in tok:
            k, v = tok.split(":", 1)
            d[str(int(k))] = int(v)
    return d
esperado = como_mapa(" ".join(f"{k}:{v}" for k, v in H["estructura"]["usuarios_por_rol"].items()))
actual = como_mapa(o)
chk("usuarios por rol", esperado, actual)

print("\n-- 5. servicios --")
r = subprocess.run(["supervisorctl", "status"], capture_output=True, text=True)
run = sum(1 for l in r.stdout.splitlines() if "RUNNING" in l)
chk("programas Supervisor RUNNING", 3, run)
for nombre, url in (("proxy /health", f"http://127.0.0.1:{PORT}/health"),
                    ("proxy /docs", f"http://127.0.0.1:{PORT}/docs"),
                    ("proxy /diagramas/", f"http://127.0.0.1:{PORT}/diagramas/")):
    rr = subprocess.run(["curl", "-s", "-m", "20", "-o", "/dev/null", "-w", "%{http_code}", url],
                        capture_output=True, text=True)
    chk(nombre, 200, rr.stdout)
rr = subprocess.run(["curl", "-s", "-m", "60", "http://127.0.0.1:8001/health"],
                    capture_output=True, text=True)
chk("embeddings /health", "ok", "ok" if '"status":"ok"' in rr.stdout else rr.stdout or "sin respuesta")

print("\n-- 6. capas de almacenamiento --")
for capa, ruta in (("L1 volumen pgdata", "/var/lib/postgresql/16/main/PG_VERSION"),
                   ("L2 volumen /proyectos", os.path.join(BASE, "sizing.conf")),
                   ("L4 config Supervisor", "/etc/supervisor/conf.d/sinagersat.conf"),
                   ("L4 entrypoint", "/usr/local/bin/startup.sh"),
                   ("L5 marcador /tmp", "/tmp/MARCADOR_L5_PERSISTENCIA-SINAGERSAT.txt"),
                   ("modelo ONNX", env("SINAGERSAT_MODELS_CACHE",
                        BASE + "/datos/modelos/fastembed_cache") + "/models--Qdrant--paraphrase-multilingual-MiniLM-L12-v2-onnx-Q")):
    exists = os.path.exists(ruta)
    checks += 1
    if not exists:
        fails += 1
    print(f"  [{'OK  ' if exists else 'FAIL'}] {capa:22} {'presente' if exists else 'AUSENTE'}: {ruta}")

# tipo de arranque detectado en el log de PostgreSQL
print("\n-- 7. cómo volvió PostgreSQL --")
try:
    log = open("/var/log/postgresql/postgresql-16-main.log", errors="ignore").read().splitlines()
    ult = [l for l in log if re.search(r"database system was (interrupted|shut down)", l)][-3:]
    for l in ult:
        print("  ", l[:110])
    if any("interrupted" in l and "not properly shut down" in l for l in log[-80:]) or \
       any("automatic recovery in progress" in l for l in log[-80:]):
        print("  [AVISO] recuperación tras caída (no hubo apagado limpio de PostgreSQL)")
except OSError as e:
    print("   sin acceso al log:", e)

print("\n" + "=" * 66)
print(f"  RESULTADO: {checks - fails}/{checks} comprobaciones correctas")
print("  " + ("✔ EL ESTADO SE CONSERVÓ ÍNTEGRO" if fails == 0 else "✘ HAY DERIVA — revisar las filas FAIL"))
print("=" * 66)
sys.exit(0 if fails == 0 else 1)
