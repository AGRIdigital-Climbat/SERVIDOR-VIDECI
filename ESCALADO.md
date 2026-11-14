# Escalado y workers — SINAGERSAT

Cómo ajustar el despliegue cuando se **clona a otro servidor** con más RAM / vCPU,
y qué se corrigió el 2026-11-13. Todo se mide sobre este despliegue real.

---

## 1. Qué cambió (13-nov-2026)

| Antes | Ahora |
|---|---|
| Workers escritos a mano en `run_api.sh` / `run_embeddings.sh` (`--workers 2`) | Se leen de **`sizing.conf`**; los scripts ya no llevan números fijos |
| Caché del modelo en **`/tmp/fastembed_cache`** → se perdía al recrear el contenedor y volvía a bajar 241 MB (2 min 13 s) | Caché persistente en `datos/modelos/fastembed_cache` + `HF_HUB_OFFLINE=1` si el modelo ya está en disco |
| Primera llamada a embeddings tardaba **2–4 s** (calentamiento ONNX en vacío) | Calentamiento en el `startup` → primera llamada real **0.09 s** |
| Nginx abría el 8080 antes de que la API estuviera lista → **rafagas de 502** en cada arranque | `run_proxy.sh` espera a `/health` de la API antes de lanzar nginx (más reintentos en el upstream). Comprobado: **0 × 502** en arranque en frío |
| Config en `/etc` (no viaja al clonar) | Plantillas en el volumen + `instalar_config.sh` las regenera |
| Puertos/rutas hardcodeados | `SINAGERSAT_PROXY_PORT`, `SINAGERSAT_REPO_DIR`, `SINAGERSAT_VENV`, … |
| Hilos de ONNX fijados a 1 en el código, ignorando `.env` | `SINAGERSAT_EMBEDDINGS_THREADS` → `EMBEDDINGS_TORCH_THREADS` + `OMP/MKL/OPENBLAS` |
| El `.env` pisaba variables exportadas (la prioridad documentada no se cumplía) | `_entorno.sh` carga el `.env` sin sobreescribir lo que ya viene del entorno |
| Parche `01_fastapi...` no aplicaba con `git apply -p1` | regenerado en formato `git diff`; nuevo `02_embeddings...`; `aplicar_parches.sh` los instala |
| Sin visibilidad de RAM/presión/RAG en el script de estado | `99_estado.sh` reescrito (cgroup, `oom_kill`, PSI, workers reales, modelo, corpus) |

Nuevos archivos: `sizing.conf`, `scripts/_entorno.sh`, `scripts/instalar_config.sh`,
`scripts/calcular_sizing.sh`, `scripts/run_proxy.sh`, `scripts/aplicar_parches.sh`,
`config/*.template`, `datos/modelos/fastembed_cache/`, `ESCALADO.md`.

Parches sobre el código del repo (2 archivos, marcados en `git status`):
`api/main.py` (generate_unique_id_function, necesario con FastAPI actual) y
`services/motoria_embeddings/main.py` (hilos + caché + calentamiento).

---

## 2. Dónde se tocan los workers

Un solo archivo: **`/proyectos/despliegue_sinagersat/sizing.conf`**

```bash
: "${SINAGERSAT_API_WORKERS:=2}"            # procesos uvicorn de la API
: "${SINAGERSAT_EMBEDDINGS_WORKERS:=1}"     # procesos uvicorn de embeddings
: "${SINAGERSAT_EMBEDDINGS_THREADS:=1}"     # CPU por worker de embeddings
: "${SINAGERSAT_API_LIMIT_CONCURRENCY:=400}"  # 503 antes de saturar la RAM
: "${SINAGERSAT_PROXY_PORT:=8080}"          # puerto que escucha nginx
: "${SINAGERSAT_MODELS_CACHE:=...}"         # caché persistente del modelo
```

Prioridad (lo primero gana):

```
variables exportadas (docker run -e)  >  /proyectos/SINAGERSAT/.env  >  sizing.conf  >  default del script
```

Aplicar cambios:

```bash
supervisorctl restart sinagersat:sinagersat-api sinagersat:motoria-embeddings
# si cambiaste puertos o timeouts del proxy:
supervisorctl restart sinagersat:sinagersat-proxy
supervisorctl status
```

---

## 3. Perfiles: qué poner según RAM y vCPU

Reglas usadas por `calcular_sizing.sh`, calibradas con lo medido aquí:

| Componente | RAM por unidad | Medido |
|---|---|---|
| worker de la API | 0.20 GiB | RSS 165–182 MB en reposo |
| worker de embeddings | 0.70 GiB | RSS 663 MB (modelo ONNX en RAM) |
| PostgreSQL | 0.40 GiB fijo | shared_buffers + backends |
| nginx + misc | 0.15 GiB fijo | |
| margen | 10 % de la RAM | |
| tope de API | = nº de vCPU | |

| Perfil | API | Embeddings | limit-concurrency | RAM estimada | Notas |
|---|---|---|---|---|---|
| 2 GiB / 4 vCPU **(actual)** | 2 | 1 | 400 | ~1.65 GiB | pico observado 1.90 GiB, `oom_kill=0` |
| 4 GiB / 4 vCPU | 4 | 1 | 800 | ~2.05 GiB | +concurrencia, mismo modelo |
| 8 GiB / 4 vCPU | 4 | 2 | 800 | ~2.75 GiB | 2ª cola de embeddings |
| 8 GiB / 8 vCPU | 8 | 2 | 1600 | ~3.55 GiB | |
| 16 GiB / 8 vCPU | 8 | 3 | 1600 | ~4.25 GiB | RAG cargado, batches grandes |
| 32 GiB / 16 vCPU | 16 | 3 | 3200 | ~5.85 GiB | a partir de aquí, sube PG `shared_buffers` |

Comprobarlo sin mover nada:

```bash
bash /proyectos/despliegue_sinagersat/scripts/calcular_sizing.sh            # servidor actual
bash /proyectos/despliegue_sinagersat/scripts/calcular_sizing.sh --sim 8 4  # simular otro
bash /proyectos/despliegue_sinagersat/scripts/calcular_sizing.sh --apply    # escribir sizing.conf
```

### Cómo leer la RAM real del contenedor

`free -h` engaña: muestra la RAM del **host**. El límite real es el cgroup:

```bash
cat /sys/fs/cgroup/memory.max      # límite duro (aquí: 2147483648 = 2 GiB)
cat /sys/fs/cgroup/memory.peak     # pico histórico
grep -E '^anon ' /sys/fs/cgroup/memory.stat   # RAM de procesos (la que importa)
grep -E '^file ' /sys/fs/cgroup/memory.stat   # caché de disco (se puede liberar)
cat /sys/fs/cgroup/memory.events   # oom_kill debe quedar en 0
cat /proc/pressure/memory          # avg10 > 5 = hay ahogo de memoria
```

En la caja actual: `anon 1.30 GiB` + `file 0.68 GiB` (recuperable) sobre 2 GiB.

### Margen real medido en este servidor

Con API=2 y embeddings=1 el contenedor vive **pegado al límite de 2 GiB**:

```
memory.current   1.96 - 2.00 GiB   (de 2.00)
memory.peak      2.00 GiB          (tocó el techo, nunca se superó)
oom_kill         0                 <-- clave: no se ha matado ningún proceso
pgscan_direct    276 605 páginas    (reclaim directo bajo ráfagas)
PSI some avg10   4-9 % durante una prueba de carga → vuelve a ~1 % a los 12 s
```

Lectura: va **estable pero sin margen**. Las ráfagas de peticiones provocan
reclaim de caché de disco (lo recupera en segundos, no hay swap significativo).
Implicaciones prácticas:

- No subir `SINAGERSAT_API_WORKERS` de 2 sin ampliar antes el límite de RAM.
- Al clonar, pedir **≥ 3 GiB** para mantener API=2 con margen, o **4 GiB** para API=4.
- En el `docker run` / compose del host: `--memory-reservation`/`mem_limit`, p. ej.

  ```yaml
  # docker-compose.yml (en el HOST, no dentro del contenedor)
  services:
    sinagersat:
      mem_limit: 4g          # era 2g -> permite API=4 + embeddings=1
      mem_reservation: 2g
      cpus: 4
  ```

- Si aparece algún `oom_kill` o la API empieza a reiniciarse:
  `SINAGERSAT_API_WORKERS=1` y reiniciar, que es lo que menos rompe el servicio.


---

## 4. Clonar a otro servidor

Qué vive en cada sitio (**importante**: `/etc` NO viaja con el volumen):

| Ruta | Qué es | Viaja al clonar |
|---|---|---|
| `/proyectos` (bind del host) | repo, `venv`, `.env`, dump, `despliegue_sinagersat/`, modelos | **sí** |
| volumen docker `sinagersat_pgdata` → `/var/lib/postgresql` | datos de PostgreSQL (1.1 GB) | **sí**, si montas el mismo volumen |
| `/etc/supervisor/conf.d/sinagersat.conf` | procesos | **no** → se regenera |
| `/etc/nginx/sites-available/sinagersat` | proxy | **no** → se regenera solo (plantilla) |
| `/usr/local/bin/startup.sh` | entrypoint que arranca PG + supervisord | **no** → debe estar en la imagen |

### Paso a paso

```bash
# 0) en el servidor nuevo: imagen con los paquetes (python3.12, postgresql-16 +
#    postgis + pgvector, nginx, supervisor, graphviz, ffmpeg) y /usr/local/bin/startup.sh

# 1) copiar el volumen del host antiguo
rsync -aH /path-antiguo/proyectos/ /home/administrator/proyectos/

# 2) arrancar el contenedor con los mismos paths y el volumen de BD
docker run -d --name sinagersat --restart unless-stopped \
  -v /home/administrator/proyectos:/proyectos \
  -v sinagersat_pgdata:/var/lib/postgresql \
  -p 8080:8080 \
  <imagen>

# 3) regenerar la configuración del sistema (Supervisor) desde el volumen
docker exec sinagersat bash /proyectos/despliegue_sinagersat/scripts/instalar_config.sh --check
docker exec sinagersat bash /proyectos/despliegue_sinagersat/scripts/instalar_config.sh

# 3b) aplicar los parches locales del código (imprescindibles)
docker exec sinagersat bash /proyectos/despliegue_sinagersat/scripts/aplicar_parches.sh --check
docker exec sinagersat bash /proyectos/despliegue_sinagersat/scripts/aplicar_parches.sh

# 4) dimensionar para la RAM/CPU de esta máquina
docker exec sinagersat bash /proyectos/despliegue_sinagersat/scripts/calcular_sizing.sh

# 5) arrancar todo
docker exec sinagersat bash /proyectos/despliegue_sinagersat/scripts/arrancar_todo.sh

# 6) verificar
docker exec sinagersat curl -s http://127.0.0.1:8080/health
curl http://<IP-NUEVO-HOST>:8080/docs
```

Condiciones y trampas:

- **No fijes la IP del contenedor en nada.** Cambia cuando se recrea la red docker
  (aquí pasó de `172.17.0.2` a `172.18.0.2`). El proxy escucha en `0.0.0.0` y el host
  publica el puerto: desde dentro se usa `127.0.0.1:8080`, nunca la IP.
- **Mantén la ruta `/proyectos/...` en el servidor nuevo.** El `venv` tiene embebida
  la ruta absoluta (`#!/proyectos/SINAGERSAT/venv/bin/python3`); si cambias el path,
  hay que recrearlo: `python3.12 -m venv --clear /proyectos/SINAGERSAT/venv && .../pip install -r requirements.txt`.
- **Si el puerto 8080 del host nuevo está ocupado**: cambia solo el mapeo
  `-p <otro>:8080`, o edita `SINAGERSAT_PROXY_PORT` en `sizing.conf` y reinicia el proxy.
- **Si el host nuevo no tiene internet**: no hay problema si copiaste
  `datos/modelos/fastembed_cache` (los scripts ponen `HF_HUB_OFFLINE=1`).
  Si falta, el primer arranque de embeddings intenta descargar 241 MB.
- **Parches locales sobre el código**: son obligatorios y no están en el repo
  (`patches/01_fastapi_generate_unique_id.patch` y
  `patches/02_embeddings_workers_cache_calentamiento.patch`). Comprobar y aplicar:

  ```bash
  bash /proyectos/despliegue_sinagersat/scripts/aplicar_parches.sh --check   # informa
  bash /proyectos/despliegue_sinagersat/scripts/aplicar_parches.sh           # aplica + reinicia
  ```

  Si alguno "no encaja", el upstream cambió esa zona: revisar el diff a mano antes
  de forzar (`git diff`, `git apply --reject`).
- **BD sin el volumen `sinagersat_pgdata`**: se crea vacía. Restaurar con
  `bash /proyectos/SINAGERSAT/despliegue/scripts/ensamblar_dump.sh` y
  `02_restaurar_bd.sh` (dump de 114 MB en 3 partes dentro del repo).

---

## 5. Sobre los workers de embeddings (por qué no basta con subir el número)

- Cada worker **carga su propia copia del modelo** (+0.70 GiB) y con
  `SINAGERSAT_EMBEDDINGS_THREADS=1` usa 1 CPU. Es decir: N workers ≈ N CPU.
- Con más workers de embeddings que vCPU no se gana nada: solo más RAM.
- Para ingestas masivas (RAG) suele convenir **1 worker y batches grandes**
  (`EMBEDDINGS_LOCAL_MAX_BATCH=128`) antes que varios workers.
- Alternativa si haces mucho RAG: subir `SINAGERSAT_EMBEDDINGS_THREADS` a 2 y
  dejar `WORKERS=1` — misma CPU total, menos RAM (un solo modelo cargado).

Comprobación rápida de throughput (con el token del `.env`):

```bash
TOK=$(grep -E '^EMBEDDINGS_API_KEY=' /proyectos/SINAGERSAT/.env | cut -d= -f2-)
curl -s -o /dev/null -w '%{http_code} %{time_total}s\n' -X POST http://127.0.0.1:8001/v1/embeddings \
  -H "Authorization: Bearer $TOK" -H 'Content-Type: application/json' \
  -d '{"model":"sentence-transformers/paraphrase-multilingual-MiniLM-L12-v2","input":["prueba"]}'
```

Medido: 1 texto 0.04–0.09 s; 32 textos 0.50 s (~16 ms/texto).

---

## 6. Troubleshooting

| Síntoma | Causa | Acción |
|---|---|---|
| `oom_kill` sube, procesos reiniciados | demasiados workers para la RAM | `calcular_sizing.sh --apply` y reiniciar; o `memory.max` mayor en el `run`/compose |
| 502 en los primeros segundos tras arrancar | nginx abrió antes que la API | revisar `logs/proxy.out.log` ("API lista: abriendo el puerto"); subir `SINAGERSAT_PROXY_WAIT` |
| Embeddings tarda 2–4 s la 1ª llamada tras el arranque | calentamiento no ejecutado | ver `logs/embeddings.out.log`: debe decir "Calentamiento completo en …" |
| Arranque de embeddings dura ~2 min | se perdió el caché del modelo | comprobar `SINAGERSAT_MODELS_CACHE` y que exista el snapshot; copiar de nuevo los 241 MB |
| `EMBEDDINGS_TORCH_THREADS` sin efecto | fastembed/ONNX leen `OMP_NUM_THREADS` | ya lo hace `run_embeddings.sh`; si editas a mano, exporta ambas |
| La API no arranca tras clonar | venv con otra ruta | recrear el venv (sección 4) |
| Cambié `sizing.conf` y nada cambia | Supervisor sigue con el proceso viejo | `supervisorctl restart sinagersat:...` (reload NO reinicia los argumentos de línea de comando) |
| `nginx: [emerg] ...` tras editar puertos | config generada inválida | `bash scripts/run_proxy.sh` a mano muestra el `nginx -t`; hay backups `.bak.*` |

Estado general en un vistazo:

```bash
bash /proyectos/despliegue_sinagersat/scripts/99_estado.sh
```
