# Diccionario de datos — `rea`

## `rea.afectacion_categoria`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_categoria` | `integer` | NO | nextval('rea.afectacion_categoria_id_... | ✔ |  |
| 2 | `nombre` | `character varying(200)` | NO |  |  |  |
| 3 | `descripcion` | `text` | sí |  |  |  |
| 4 | `orden` | `integer` | NO | 0 |  |  |

## `rea.estado_reporte`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_estado` | `integer` | NO | nextval('rea.estado_reporte_id_estado... | ✔ |  |
| 2 | `nombre` | `character varying(100)` | NO |  |  |  |
| 3 | `descripcion` | `text` | sí |  |  |  |
| 4 | `orden` | `integer` | NO | 0 |  |  |

## `rea.reporte_afectacion`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_reporte` | `integer` | NO |  | ✔ | ✔ |
| 2 | `id_categoria` | `integer` | NO |  | ✔ | ✔ |

## `rea.reporte_evento`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_reporte` | `integer` | NO | nextval('rea.reporte_evento_id_report... | ✔ |  |
| 2 | `id_usuario` | `integer` | NO |  |  | ✔ |
| 3 | `id_departamento` | `integer` | NO |  |  | ✔ |
| 4 | `id_provincia` | `integer` | NO |  |  | ✔ |
| 5 | `id_municipio` | `integer` | NO |  |  | ✔ |
| 6 | `comunidad` | `character varying(200)` | NO |  |  |  |
| 7 | `fecha_evento` | `character varying(20)` | NO |  |  |  |
| 8 | `hora_evento` | `character varying(10)` | sí |  |  |  |
| 9 | `fecha_reporte` | `timestamp without time zone` | sí | now() |  |  |
| 10 | `id_tipo_evento` | `integer` | NO |  |  | ✔ |
| 11 | `coordenada_lat` | `numeric(10,7)` | sí |  |  |  |
| 12 | `coordenada_lon` | `numeric(10,7)` | sí |  |  |  |
| 13 | `fotografia` | `text` | sí |  |  |  |
| 14 | `descripcion` | `text` | sí |  |  |  |
| 15 | `id_estado` | `integer` | NO | 1 |  | ✔ |
| 16 | `id_edan` | `bigint` | sí |  |  | ✔ |

