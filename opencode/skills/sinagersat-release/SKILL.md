---
name: SINAGERSAT Release
description: Traer cambios desde el servidor de desarrollo al despliegue de SINAGERSAT de forma segura. Validar un manifiesto de release, aplicar código + migraciones + config + deps en este servidor, verificar con pruebas doradas y registrar el resultado; revertir si falla. También empaquetar cambios desde desarrollo y responder qué versión está desplegada.
---

# SINAGERSAT release

Servidor de producción contenido en `/proyectos`. Este skill gestiona el ciclo
**recibir manifiesto → validar → aplicar → verificar → registrar**, y el modo
**empaquetar** para el servidor de desarrollo.

## Contexto obligatorio de este servidor

- Repo `despliegue` en `/proyectos/SINAGERSAT`; carpeta de operación en
  `/proyectos/despliegue_sinagersat` (fuera del git: `sizing.conf`, `scripts/`, `patches/`,
  `registros/`, `backups/`, `entradas/`, `datos/modelos/`).
- Sin systemd. Los procesos los maneja Supervisor:
  `sinagersat:sinagersat-api`, `sinagersat:motoria-embeddings`, `sinagersat:sinagersat-proxy`.
- API interna `127.0.0.1:8000`; embeddings `127.0.0.1:8001` (solo local); proxy público Nginx `:8080`.
- BD PostgreSQL 16 + PostGIS + pgvector, `db_sinagersat`, credenciales en `DATABASE_URL` del `.env`.
- Límite real de RAM: cgroup `memory.max` (leerlo, no confiar en `free`).
- Pines obligatorios: `sqlalchemy>=2.0,<2.1`, `torch` versión `+cpu`.
- Parches locales obligatorios: `patches/01_fastapi_generate_unique_id.patch` y
  `patches/02_embeddings_workers_cache_calentamiento.patch` (se re-aplican con
  `scripts/aplicar_parches.sh`).

## Prohibiciones (no negociables, sin excepciones "rápidas")

1. **No** ejecutar `despliegue/scripts/desplegar_todo.sh`, `05_instalar_servicios.sh`,
   `02_restaurar_bd.sh` ni `01_instalar_postgres.sh`: asumen systemd y/o **borran datos**.
2. **No** editar `api/`, `services/` ni `database/` a mano en este servidor. Cambios de app
   entran solo por commit/parche desde desarrollo.
3. **No** `pip install -r requirements.txt` sin volver a fijar los pines después, ni
   permitir que aparezca un torch sin `+cpu` (quedan ~3 GB de disco).
4. **No** sobrescribir `/proyectos/SINAGERSAT/.env`: solo **añadir** claves nuevas tras pedirlas,
   jamás tocar las existentes (contienen secretos en uso).
5. **No** aplicar un release sin backup de BD previo no vacío (`backups/pre_update_*.dump`).
6. **No** confiar en "el script del repo ya lo reinicia": `actualizar.sh` no toca embeddings
   en este entorno. Siempre: `supervisorctl restart` de los tres programas.
7. **No** continuar si la verificación falla: se revierte primero, se informa después.

## Modo A — aplicar un release en este servidor

Pedido típico: "aplicá el release v2.64.0", "traé los cambios de desarrollo", "acá está el MD".

1. **Ubicar el paquete.** Buscar en `/proyectos/despliegue_sinagersat/entradas/` un
   `sinagersat-release-*.tar.gz` o un `MANIFIESTO.md`/`RELEASE-*.md` suelto. Si no hay nada,
   pedir el paquete (o el push a GitHub) en lugar de suponer.
2. **Desempaquetar** en `registros/<release>-<fecha>/paquete/` (no en `/tmp`: se pierde).
3. **Leer y validar el manifiesto** contra la tabla V1–V12 de la sección "Validación".
   Mostrar la tabla de validación. Cualquier abort → se detiene acá, sin tocar el servidor.
4. **Inventario del delta** (mostrar, no interpretar en silencio):
   `git log --oneline <base>..<nuevo>`, `git diff --stat`, rutas de migración nuevas,
   diff de `requirements.txt`, diff de `.env.example`.
5. **Línea base.** Ejecutar `scripts/verificar_release.sh --guardar
   registros/<release>/verificacion_antes.json` (estado ANTES de tocar nada).
6. **Backup.** `pg_dump -h 127.0.0.1 -U sinagersat -d db_sinagersat -F c -f
   backups/pre_update_<ts>.dump` y comprobar que el archivo no esté vacío.
7. **Worktree limpio.** Si hay cambios locales (los parches), `git stash push -m "parches
   pre <release>"`; los parches se re-aplican en el paso 10.
8. **Código.** `git fetch origin && git checkout <nuevo_commit>` (o `git am paquete/*.patch`
   si vino por paquete). Prohibido `git pull` a secas si hay desfase de ramas: avisar y
   pedir que el merge se haga en desarrollo.
9. **Dependencias.** `venv/bin/pip install -r requirements.txt` y después
   `venv/bin/pip install "sqlalchemy>=2.0,<2.1"`; verificar `venv/bin/pip show torch | head -2`
   → debe decir `+cpu`. Si aparece algo que sube de 500 MB, avisar antes de instalar.
10. **Entorno.** Comparar claves de `.env.example` vs `.env`; añadir las faltantes con el valor
    de ejemplo del manifiesto y **registrarlo** en `cambios_locales.jsonl`.
11. **Migraciones pendientes**, solo las declaradas y solo las que falten:
    tabla de control `despliegue.migraciones_aplicadas(nombre, sha256, aplicado_en)`
    (crearla si no existe). Aplicar en orden de `ls -1v` con `psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f`.
    Las que necesiten superusuario (`CREATE EXTENSION`) correrlas como `postgres`.
    Insertar la fila de control dentro de la misma transacción.
12. **Parches y config.** `bash scripts/aplicar_parches.sh --no-restart`,
    `bash scripts/instalar_config.sh`, y `bash scripts/calcular_sizing.sh` para confirmar que
    los workers siguen siendo adecuados a la RAM de esta caja.
13. **Reiniciar** los tres programas (en ese orden) y esperar a RUNNING:
    `supervisorctl restart sinagersat:sinagersat-api sinagersat:motoria-embeddings sinagersat:sinagersat-proxy`
14. **Verificar.** `scripts/verificar_release.sh --comparar registros/<release>/verificacion_antes.json
    --guardar registros/<release>/verificacion_despues.json`, **más** las pruebas específicas del
    manifiesto (`verificacion:`). Cualquier FAIL → paso 16.
15. **Registrar y reportar.** Escribir `aplicadas.jsonl`, `INDICE.md`, `informe.md`.
    Si el release tocó el esquema de BD, regenerar diagramas
    (`diagramas/generar_diagramas.py` + `dot -Tpng`) y registrar en `cambios_locales.jsonl`.
16. **Revertir** si algo falló:
    `git checkout <base_commit>` → aplicar parches → reinstalar deps con pines si se tocó
    requirements → `supervisorctl restart` → verificar. Si una migración dañó datos,
    restaurar `pre_update_<ts>.dump` con `pg_restore --clean --if-exists` (pedir confirmación).
    Registrar con `resultado:"revertido"` y el `motivo` literal. **Nunca** dejar el intento sin registrar.

## Modo B — empaquetar desde desarrollo

Cuando el usuario está en el servidor de desarrollo (o pide qué llevar):
ejecutar/guía `scripts/paquete_release.sh <base_commit_o_tag> [nuevo_ref]`.
Entrega `sinagersat-release-<versión>-<fecha>.tar.gz` con parches, migraciones, freezes,
`openapi.json` y un `MANIFIESTO.md` **pre-rellenado** (el humano completa `verificacion:` y `rollback:`).
Explicar que ese archivo va en el directorio `entradas/` de este servidor.

## Modo C — consultar el estado del despliegue

Responder desde el registro, sin relecturar el disco:

```bash
tail -3 /proyectos/despliegue_sinagersat/registros/aplicadas.jsonl
tail -3 /proyectos/despliegue_sinagersat/registros/cambios_locales.jsonl
cd /proyectos/SINAGERSAT && git log --oneline -1 && git status --short
bash /proyectos/despliegue_sinagersat/scripts/99_estado.sh
```

## Registro obligatorio (por defecto, siempre)

- Todo release → entrada en `aplicadas.jsonl` + carpeta `registros/<release>/`, **incluidos
  los fallidos y revertidos**.
- Toda edición fuera del repo → entrada en `cambios_locales.jsonl` con `de`/`a`/`motivo`/`reversible`.
- Secretos redactados: longitud y fuente, nunca el valor.
- Antes de escribir en `registros/`, verificar que exista; si falta la estructura, crearla y avisar.

## Informe final (formato fijo, ~10 líneas)

```
release:      v2.64.0   (5635888 → a1b2c3d)
resultado:    ÉXITO  |  pruebas 14/14
tocó:         2 migraciones, 0 deps, 1 var .env, 3 rutas nuevas
BD:           backup backups/pre_update_20261114_1005.dump (412 MB)
servicios:    api/embeddings/proxy RUNNING, 0 reinicios inesperados
API:          464 → 466 rutas (+2), 0 desaparecidas, 0 cambios de esquema
RAM/CPU:      1.96/2.00 GiB, workers 2/1 (sin cambios)
tiempo:       2 min 48 s de inactividad
revertir:     bash …/actualizar (Modo A paso 16) o git checkout 5635888 + ese backup
registrado:   registros/v2.64.0-20261114/informe.md
```

## Validación del manifiesto (V1–V12, fail-closed)

| # | Regla | Acción |
|---|---|---|
| V1 | `formato == sinagersat-release` y `version_manifest` soportada | abortar |
| V2 | `base_commit` == último `nuevo_commit` exitoso de `registros/aplicadas.jsonl` | abortar (releases saltados) |
| V3 | `tipo` incluye `migraciones` ⇒ lista con `archivo`, `sha256` y `aplicada_en_dev: si` | abortar |
| V4 | el `.sql` está en el paquete y el sha256 coincide | abortar |
| V5 | `idempotente: no` o `destructivo: si` | mostrar el SQL y pedir confirmación explícita |
| V6 | `contrato.rompe: si` sin `clientes_afectados` | abortar |
| V7 | `entorno.nuevas` ⇒ las claves ya existen en el `.env` local | abortar y listar faltantes |
| V8 | `dependencias` toca `sqlalchemy`/`torch` sin pin | abortar (`sqlalchemy<2.1`, torch `+cpu`) |
| V9 | `verificacion` tiene ≥1 prueba con valor esperado concreto | abortar |
| V10 | worktree sucio en archivos que el paquete toca | stash + avisar |
| V11 | HEAD != `base_commit` | avisar del desfase y confirmar |
| V12 | backup `pre_update` creado y no vacío | abortar |

## Pruebas doradas (las 13 de `scripts/verificar_release.sh`)

Valores verificados en este servidor el 2026-11-14 (13/13 OK, firma OpenAPI `a340b3ffecb8fd9a`):

| id | esperado |
|---|---|
| health / docs / diagramas / deptos | HTTP 200 por el proxy `:8080` |
| deptos_n | 9 |
| censo_poblacion | 11365333 |
| tablas | 142 |
| municipios | 343 |
| fk | 253 |
| extensiones | `postgis,vector` |
| embeddings_d | 384 |
| supervisor | 3 programas RUNNING |
| oom_kill | 0 |

Reglas de interpretación:

- Una prueba dorada que cambia de valor **no es automáticamente un error** (puede ser un backfill
  esperado): mostrar `antes → después`, preguntar y, si el usuario lo confirma, volver a guardar
  la línea base con `--guardar registros/baseline/golden.json`.
- Lo que **sí** es fallo silencioso y hay que tratarlo como tal: rutas que desaparecen, campos que
  se renombran, `oom_kill > 0`, embeddings que dejan de devolver 384.
- `--comparar` sale con código **1** ante cualquier diferencia; `--admitir-diferencias` solo cuando
  el manifiesto anuncia cambios de contrato aprobados.

## Límites del skill

- No decide la política de ramas: si `base_commit` no es el HEAD local o el merge no está hecho,
  se frena y devuelve el problema a desarrollo.
- No puede verificar el 81 % de operaciones que requieren token hasta que exista una cuenta de
  prueba; si falta, decirlo explícitamente en el informe ("cobertura de verificación: 18 %").
- No toca `uploads/`, `datos/modelos/`, ni el volumen de BD salvo en el paso de restauración autorizado.
