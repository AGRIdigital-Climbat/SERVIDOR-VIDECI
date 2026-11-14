# Despliegue SINAGERSAT — carpeta de trabajo

**Ubicación:** `/proyectos/despliegue_sinagersat`
**Código clonado:** `/proyectos/SINAGERSAT` (rama `despliegue`)
**Fecha de inicio:** 2026-11-10

Todo lo que genera este despliegue (logs, scripts propios, config de Supervisor)
vive aquí, sin tocar los scripts originales del repo.

```
/proyectos/despliegue_sinagersat/
├── README.md                     ← este archivo (bitácora y estado)
├── ESCALADO.md                   ← workers, RAM/CPU y cómo clonar a otro servidor
├── ENLACES_API.md                ← inventario de las 464 rutas
├── sizing.conf                   ← ★ AJUSTE DE WORKERS / puertos / caché de modelos
├── config/
│   ├── supervisor-sinagersat.template  ← fuente de verdad de los programas (con __BASE__/__REPO__)
│   ├── nginx-sinagersat.template       ← fuente de verdad del proxy (:8080 → API + /diagramas/)
│   └── sinagersat-supervisor.conf      ← OBSOLETO (Fase 7, 2026-11-10); usar la plantilla
├── datos/
│   └── modelos/fastembed_cache/  ← modelo ONNX de embeddings (241 MB, persistente)
├── diagramas/                    ← diagramas ER + index.html (se sirven en /diagramas/)
├── dump/                         ← (respaldo local del dump, si se copia aquí)
├── logs/
│   ├── api.out.log               ← salida de la API (Supervisor)
│   ├── embeddings.out.log        ← salida de embeddings (Supervisor)
│   └── proxy.out.log             ← salida del proxy (Supervisor)
└── scripts/
    ├── _entorno.sh               ← include: resuelve BASE/REPO/VENV + sizing.conf + .env
    ├── run_api.sh                ← wrapper Supervisor (workers de sizing.conf)
    ├── run_embeddings.sh         ← wrapper Supervisor (workers/hilos/caché offline)
    ├── run_proxy.sh              ← wrapper Supervisor (render nginx + espera a la API)
    ├── instalar_config.sh        ← reinstala /etc desde las plantillas (al clonar)
    ├── aplicar_parches.sh        ← aplica los parches del repo (01 FastAPI, 02 embeddings)
    ├── calcular_sizing.sh        ← propone workers según RAM/vCPU (--sim, --apply)
    ├── 99_estado.sh              ← estado general (config, procesos, RAM, RAG, presión)
    ├── 10_endurecer_postgres.sh  ← Fase 3: Postgres solo local + timezone
    ├── 20_instalar_supervisor.sh ← Fase 7 (histórico)
    ├── 30_copiar_dump.sh         ← Fase 2b: valida y copia el dump al repo
    └── arrancar_todo.sh          ← arranque tras reinicio (config + PG + Supervisor)
```

## Estado de fases

| Fase | Descripción | Estado |
|---|---|---|
| 1 | Paquetes del sistema (apt) | ✅ PG 16.15, PostGIS 3.4.2, pgvector 0.6.0, Supervisor |
| 2 | Clone del repo `despliegue` | ✅ hecho (195 MB) |
| 3 | PostgreSQL sin systemd + endurecido | ✅ solo `127.0.0.1:5432`, scram-sha-256, La Paz |
| 4 | Restaurar BD (8 esquemas) | ✅ **2026-11-11**: dump por partes ensamblado y restaurado (9 deptos / 113 provs / 343 munis / 149 tablas) |
| 5 | venv + dependencias (torch CPU) | ✅ venv 2.9 GB, core + MotorIA OK |
| 6 | `.env` + `LLM_API_KEY` | ✅ generado (`600`); falta `LLM_API_KEY` de Groq |
| 7 | Supervisor (API + embeddings) | ✅ API `:8000` y embeddings `:8001` RUNNING |
| 8 | Verificación | ✅ `06_verificar.sh` sin fallos (solo avisos de systemd, esperado) |
| 9 | Publicación (Nginx :8080) | ✅ API + `/diagramas/` por el puerto publicado del host |
| 10 | Workers configurables + embeddings | ✅ **2026-11-13**: `sizing.conf`, caché persistente, arranque sin 502 — ver `ESCALADO.md` |

## Workers y dimensionamiento

**Archivo a editar: [`sizing.conf`](sizing.conf)** (detalle y tablas de perfiles en
[`ESCALADO.md`](ESCALADO.md)).

```bash
SINAGERSAT_API_WORKERS=2            # procesos uvicorn de la API
SINAGERSAT_EMBEDDINGS_WORKERS=1     # procesos uvicorn de embeddings (cada uno ~0.7 GiB)
SINAGERSAT_EMBEDDINGS_THREADS=1     # CPU por worker de embeddings
SINAGERSAT_API_LIMIT_CONCURRENCY=400  # devuelve 503 antes de saturar la RAM
SINAGERSAT_PROXY_PORT=8080          # puerto interno del proxy
SINAGERSAT_MODELS_CACHE=...         # caché persistente del modelo ONNX
```

Aplicar cambios:

```bash
supervisorctl restart sinagersat:sinagersat-api sinagersat:motoria-embeddings
bash scripts/99_estado.sh          # confirma procesos, puertos, RAM y presión
```

Para saber qué poner en un servidor más grande (o simularlo):

```bash
bash scripts/calcular_sizing.sh              # RAM/vCPU reales de este contenedor
bash scripts/calcular_sizing.sh --sim 8 4    # 8 GiB / 4 vCPU
bash scripts/calcular_sizing.sh --apply      # reescribe sizing.conf
```

Al **clonar a otra máquina**: los puertos y rutas de `/etc` no viajan en el
volumen → `bash scripts/instalar_config.sh` los regenera desde las plantillas de
`config/`. Guía completa (volumen de PG, venv con ruta embebida, sin internet,
puerto ocupado): `ESCALADO.md`, sección 4.

### Correcciones de la sesión del 13-11

| Problema detectado | Corrección |
|---|---|
| Workers fijados a mano en los scripts | `sizing.conf` + `_entorno.sh` (prioridad entorno > `.env` > sizing) |
| Caché del modelo en `/tmp` (241 MB, se perdía; re-descarga de 2 min 13 s) | movido a `datos/modelos/fastembed_cache`, `FASTEMBED_CACHE_PATH` + `HF_HUB_OFFLINE` |
| 1ª llamada a embeddings tardaba 2-4 s | calentamiento en el `startup` del servicio → ahora 0.09 s |
| 502 en los primeros segundos de cada arranque | `run_proxy.sh` espera a la API; reintentos en el upstream. Prueba de arranque en frío: **0 × 502** |
| `EMBEDDINGS_TORCH_THREADS` del `.env` ignorado | `run_embeddings.sh` lo exporta también como `OMP/MKL/OPENBLAS_NUM_THREADS` |
| Config de Supervisor solo en `/etc` | plantillas en `config/` + `instalar_config.sh` |
| Sin observabilidad de RAM/presión/RAG | `99_estado.sh` muestra cgroup, `oom_kill`, PSI, RAG y workers reales |
| El `.env` sobreescribía variables ya exportadas (contradecía la prioridad documentada) | `_entorno.sh` lo carga sin pisar lo que viene del entorno: entorno > `.env` > `sizing.conf` |
| `patches/01_*.patch` no aplicaba con `git apply -p1` | regenerado en formato `git diff` + `patches/02_embeddings_workers_cache_calentamiento.patch` + `scripts/aplicar_parches.sh` |


## Incidencias resueltas

1. **SQLAlchemy 2.1 rompía la conexión** (`ModuleNotFoundError: psycopg`):
   la 2.1 cambió el driver por defecto de `postgresql://` a psycopg3, pero el
   código usa `psycopg2` directo. Se fijó `sqlalchemy>=2.0,<2.1` (instalada 2.0.57).
   Repetir tras un redeploy: `venv/bin/pip install "sqlalchemy>=2.0,<2.1"`.
2. **FastAPI rechazaba `generate_unique_id=`** (kwarg inexistente). Parche aplicado
   en `api/main.py` → `generate_unique_id_function=`. Diff reproducible en
   `patches/01_fastapi_generate_unique_id.patch`.
3. **`supervisorctl` usa nombres de grupo** (`sinagersat:sinagersat-api`), no el
   nombre corto. El script 20 ya está corregido.
4. **El modelo de embeddings se guardaba en `/tmp/fastembed_cache`** (default de
   fastembed): se perdía al recrear el contenedor y la re-descarga tardaba 2 min 13 s.
   Ahora vive en `datos/modelos/fastembed_cache` (241 MB, dentro del volumen) y se pasa
   por `FASTEMBED_CACHE_PATH`; si el snapshot existe se fuerza `HF_HUB_OFFLINE=1`.
5. **La 1ª llamada a embeddings tardaba 2-4 s** (calentamiento de ONNX en vacío).
   Parche en `services/motoria_embeddings/main.py`: calentamiento en el `startup`,
   `EMBEDDINGS_TORCH_THREADS` respetado y caché por defecto. Diff reproducible en
   `patches/02_embeddings_workers_cache_calentamiento.patch`. Reposicionar con:
   `cd /proyectos/SINAGERSAT && git apply patches_ruta` (ver `ESCALADO.md` §4).

## Bloqueo del dump — RESUELTO (2026-11-11)

El commit `5635888` de la rama `despliegue` subió el dump **comprimido en 3 partes**:

```
despliegue/dump/db_sinagersat_20261105_135537.sql.gz.00   40 MiB
despliegue/dump/db_sinagersat_20261105_135537.sql.gz.01   40 MiB
despliegue/dump/db_sinagersat_20261105_135537.sql.gz.02   29 MiB
```

Total 114 509 157 bytes → ~406 MB descomprimido. `02_restaurar_bd.sh` detecta las
partes y llama a `ensamblar_dump.sh` (concatena, `gzip -t`, `gunzip`, valida
postgis/vector). No hace falta copiar ningún archivo a mano.

Restauración ejecutada el 2026-11-11:

```bash
cd /proyectos/SINAGERSAT && git merge --ff-only origin/despliegue   # 4c54340 -> 5635888
bash despliegue/scripts/02_restaurar_bd.sh
```

Resultado: 8 esquemas (`edan, motor_ia, rea, repositorio, rida, shared, sinb, usuarios`),
PostGIS 3.4.2, pgvector 0.6.0, 149 tablas, 9/113/343 deptos/provs/munis.

## Verificación funcional (2026-11-11)

| Prueba | Resultado |
|---|---|
| `/health` | 200 `{"status":"ok"}` |
| `/docs`, `/docs/v1`, `/docs/v2` | 200 |
| `/api/v1/shared/departamentos` | 200, 9 deptos |
| `/api/v1/shared/censo/poblacion/nacional` | 200, 11 365 333 hab. |
| `/api/v1/shared/municipios?limit=2` | 200, datos + relaciones |
| Embeddings `POST /v1/embeddings` | 200, vector 384 dims (2.3 s) |
| Acceso por la IP del contenedor `$(hostname -I):8000` | 200 (bind `0.0.0.0`) |

## Diagramas de la base de datos

En `/proyectos/despliegue_sinagersat/diagramas/` hay diagramas ER generados desde la BD:

```bash
# visor interactivo (servido por Nginx bajo /diagramas/)
http://<IP-DEL-HOST>:8080/diagramas/index.html

# o abrir/copiar los SVG
docker cp <contenedor>:/proyectos/despliegue_sinagersat/diagramas ./diagramas
```

Incluye `esquemas.svg` (mapa entre esquemas), `er_<esquema>.svg` (uno por esquema),
`diccionario_<esquema>.md` (todas las columnas) y `generar_diagramas.py` para regenerarlos.
Ver `diagramas/README.md`.

## Comandos por fase (una vez haya dump)

```bash
# Fase 3 — endurecer PostgreSQL (solo 127.0.0.1)
bash /proyectos/despliegue_sinagersat/scripts/10_endurecer_postgres.sh

# Fase 4 — restaurar BD
cd /proyectos/SINAGERSAT && bash despliegue/scripts/02_restaurar_bd.sh

# Fase 5 — venv + dependencias (torch CPU)
cd /proyectos/SINAGERSAT && bash despliegue/scripts/03_instalar_api.sh

# Fase 6 — .env (después editar LLM_API_KEY de Groq)
cd /proyectos/SINAGERSAT && bash despliegue/scripts/04_configurar_env.sh

# Fase 7 — Supervisor
bash /proyectos/despliegue_sinagersat/scripts/20_instalar_supervisor.sh

# Fase 8 — verificación
cd /proyectos/SINAGERSAT && bash despliegue/scripts/06_verificar.sh
bash /proyectos/despliegue_sinagersat/scripts/99_estado.sh
```

## URLs y puertos

Arquitectura de publicación: el host publica su **8080 → 8080 del contenedor**
(donde Nginx, `sinagersat-proxy` bajo Supervisor, sirve API + diagramas).
El 8000 del host estaba ocupado, por eso se usa el 8080.

> La IP interna del contenedor **cambia** si se recrea la red docker
> (172.17.0.2 el 11-nov, 172.18.0.2 desde el 13-nov). No dependas de la IP:
> usa `-p 8080:8080` y, desde dentro, `127.0.0.1`. El gateway del host
> también cambia: compruébalo con `hostname -I` y `ip route | awk '/default/{print $3}'`.

| Servicio | URL | Acceso |
|---|---|---|
| **API** | `http://<IP-DEL-HOST>:8080` | **público** |
| Swagger | `http://<IP-DEL-HOST>:8080/docs` · v1 `/docs/v1` · v2 `/docs/v2` | público |
| Health | `http://<IP-DEL-HOST>:8080/health` | público |
| Diagramas BD | `http://<IP-DEL-HOST>:8080/diagramas/` | público |
| API interna (contenedor) | `http://127.0.0.1:8000` | solo local |
| Embeddings | `http://127.0.0.1:8001` | solo local |
| PostgreSQL | `127.0.0.1:5432` | solo local (endurecido) |

Config del proxy: `/etc/nginx/sites-available/sinagersat` (symlink en `sites-enabled/`).
`/` → `127.0.0.1:8000`; `/diagramas/` → `/proyectos/despliegue_sinagersat/diagramas/`.

```bash
# estado del proxy
supervisorctl status sinagersat:sinagersat-proxy
nginx -t
curl -s http://127.0.0.1:8080/health
```

> El proxy depende del mapeo `8080` del host. Si se elimina el contenedor auxiliar
> que publica ese puerto, la API deja de ser accesible desde fuera (interna sigue igual).

## Credenciales iniciales

- BD: `sinagersat` / `12345678` (cambiar en producción)
- `JWT_SECRET`, `API_AUTH_TOKEN`, `EMBEDDINGS_LOCAL_TOKEN`: aleatorios (`.env`, chmod 600)
- `LLM_API_KEY`: **vacío** → rellenar con clave de Groq para MotorIA

## Notas

- Sin systemd: procesos vía Supervisor (`supervisorctl status`).
- Reinicio del contenedor → ejecutar `scripts/arrancar_todo.sh`
  (o añadirlo al entrypoint) porque Supervisor no arranca solo.
- RAM: 3.3 GiB + 3.8 GiB swap → 2 workers API / 1 embeddings. Vigilar OOM.
- El puerto 8000 debe estar publicado por el host (`-p 8000:8000` o `network_mode: host`).
