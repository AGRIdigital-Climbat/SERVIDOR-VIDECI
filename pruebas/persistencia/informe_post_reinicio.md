# Verificación de persistencia tras reinicio — 2026-11-14

**Resultado: ✔ LOS DATOS PERMANECEN.** 13/13 pruebas doradas, 0 diferencias con la línea base,
0 respuestas 502/503/504 y 2/2 registros de prueba visibles **por API** y en BD.

## Qué se reinició

| | |
|---|---|
| Tipo | `docker restart` (mismo contenedor `1a77c08855ab`, no recreación) |
| Inicio del PID 1 | Sat Nov 14 12:49:18 2026 |
| Prueba aplicada | 2 registros creados **vía HTTP** `POST /api/v1/edan/localidades` con JWT de `7051296` (ids 343714 / 343715) + `CHECKPOINT` |

## Evidencia

| Comprobación | Antes | Después | |
|---|---|---|---|
| `edan.edan_localidades` ids de prueba | presentes | **343714 y 343715 presentes** (poblaciones 1101/1102) | ✔ |
| Lectura por API con login nuevo | 2/2 visibles | **2/2 visibles** (41 reportes del usuario) | ✔ |
| `edan.edan` | 6 | 6 | ✔ |
| `shared.municipio` | 343 | 343 | ✔ |
| md5 nombres de municipios | `e88529b2ecb2e92435aec8d3a892393a` | **idéntico** | ✔ |
| Pruebas doradas (13) | APROBADO | **APROBADO, 0 diferencias** | ✔ |
| Firma OpenAPI | `a340b3ffecb8fd9a` (464 rutas / 728 ops) | **idéntica** | ✔ |
| PostgreSQL / Supervisor / proxy | OK 3/3 200 | **OK 3/3 200** | ✔ |
| Acceso por el host `172.18.0.1:8080` | 200 | **200** en `/health`, `/docs`, `/diagramas/`, datos | ✔ |
| 502/503/504 tras el reinicio | — | **0** (la puerta de arranque del proxy funcionó) | ✔ |
| Marcadores `/etc` y `/tmp` | presentes | **presentes** (coherente con `restart`) | ✔ |
| Modelo ONNX en caché persistente | 241 M | **241 M, cargado offline** | ✔ |
| Repo git de la operación + registro | `0fa48d1` tag `inicio-20261114`, 6 entradas | **idéntico** | ✔ |
| Skill enlazado | presente | **presente** | ✔ |
| RAM / `oom_kill` | 1.87 GiB / 0 | 1.98 GiB / **0**, presión 0.00 | ✔ |
| Workers de la API | 2 | **2** (vienen de `sizing.conf`) | ✔ |

## Conclusiones

1. **Los datos sobreviven** porque viven en volúmenes: `sinagersat_pgdata` (PostgreSQL) y el
   bind `/proyectos`. El reinicio no los toca.
2. **El arranque automático funciona**: `startup.sh` levantó PostgreSQL, Supervisor volvió a
   traer los 3 programas y el proxy abrió el 8080 **solo después** de que la API respondió
   (por eso 0 × 502, el defecto que corregimos el 13-11).
3. **Config, skill, registro y repositorio de operación persisten** (están en el volumen).
4. **No queda probado** el caso de *recrear* el contenedor desde la imagen (se perdería `/etc`;
   la recuperación existe: `scripts/instalar_config.sh`). Cuando quieras, lo testeamos.

## Limpieza pendiente

```bash
curl -X DELETE -H "Authorization: Bearer <TOKEN>" http://127.0.0.1:8080/api/v1/edan/localidades/343714
curl -X DELETE -H "Authorization: Bearer <TOKEN>" http://127.0.0.1:8080/api/v1/edan/localidades/343715
bash scripts/prueba_persistencia.sh --limpiar   # si algún día se correra --crear
```
