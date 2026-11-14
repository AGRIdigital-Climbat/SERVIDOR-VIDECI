# Índice de releases y estados — SINAGERSAT

| Fecha | Evento | Resultado | Detalle |
|---|---|---|---|
| 2026-11-14 | línea base de pruebas doradas (13 comprobaciones, OpenAPI `a340b3ffecb8fd9a`, 464 rutas / 728 ops) | APROBADO | `baseline/golden_20261114_pre-reinicio.json` |
| 2026-11-14 | prueba de persistencia: 2 registros EDAN creados por API (`343714`, `343715`) | **PERMANECEN** tras `docker restart` (13/13 doradas, 0 diferencias, 0 x 502) | `../pruebas/persistencia/NOTA-PRUEBA.md` + `informe_post_reinicio.md` |

Formatos de las bitácoras: `aplicadas.jsonl` (un JSON por release, incluidos los revertidos) y
`cambios_locales.jsonl` (todo lo que se modifica fuera del repo). Ver
`opencode/skills/sinagersat-release/SKILL.md`, sección "Registro obligatorio".
| 2026-11-14 | limpieza de datos operativos (quedan solo catálogos + geografía + censo + SINB) | **OK** 26/26 aserciones · 14 161 filas y 429 usuarios fuera · respaldo `backups/limpieza_20261114_132045.dump` | `limpieza_20261114.md` |
| 2026-11-14 | **reinicio de máquina** (host) con la BD ya limpia | **ÍNTEGRA: 57/57 comprobaciones**, 358 índices btree y 17 tablas sin errores (amcheck), 0 diferencias con la línea base, 0 × 502 | `informe_post_reinicio_20261114.txt` |
