# Diccionario de datos — `shared`

## `shared.comunidades`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `codigo_ine` | `text` | NO |  | ✔ |  |
| 2 | `nombre` | `text` | NO |  |  |  |
| 3 | `tipo_unidad` | `text` | NO | 'Comunidad'::text |  |  |
| 4 | `personas` | `integer` | NO | 0 |  |  |
| 5 | `viviendas` | `integer` | NO | 0 |  |  |
| 6 | `lat` | `numeric(10,7)` | sí |  |  |  |
| 7 | `lon` | `numeric(10,7)` | sí |  |  |  |
| 8 | `area_oficial` | `text` | sí |  |  |  |
| 9 | `id_municipio` | `integer` | NO |  |  | ✔ |
| 10 | `geom` | `geometry(Point,4326)` | sí |  |  |  |
| 11 | `id_departamento` | `integer` | NO |  |  |  |
| 12 | `id_provincia` | `integer` | NO |  |  |  |

## `shared.cultivo`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `integer` | NO |  | ✔ |  |
| 2 | `nombre` | `text` | NO |  |  |  |
| 3 | `grupo` | `text` | NO |  |  |  |

## `shared.departamento`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `integer` | NO |  | ✔ |  |
| 2 | `codigo_ine` | `character varying(2)` | NO |  |  |  |
| 3 | `nombre` | `character varying(100)` | NO |  |  |  |

## `shared.manzanos`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `codigo_ine` | `text` | NO |  | ✔ |  |
| 2 | `nombre` | `text` | NO |  |  |  |
| 3 | `tipo_unidad` | `text` | NO | 'Manzano'::text |  |  |
| 4 | `personas` | `integer` | NO | 0 |  |  |
| 5 | `viviendas` | `integer` | NO | 0 |  |  |
| 6 | `lat` | `numeric(10,7)` | sí |  |  |  |
| 7 | `lon` | `numeric(10,7)` | sí |  |  |  |
| 8 | `area_oficial` | `text` | sí |  |  |  |
| 9 | `id_municipio` | `integer` | NO |  |  | ✔ |
| 10 | `geom` | `geometry(MultiPolygon,4326)` | sí |  |  |  |
| 11 | `id_departamento` | `integer` | NO |  |  |  |
| 12 | `id_provincia` | `integer` | NO |  |  |  |

## `shared.municipio`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `integer` | NO |  | ✔ |  |
| 2 | `codigo_ine` | `character varying(6)` | NO |  |  |  |
| 3 | `id_departamento` | `integer` | NO |  |  |  |
| 4 | `id_provincia` | `integer` | NO |  |  |  |
| 5 | `nombre` | `character varying(100)` | NO |  |  |  |
| 6 | `geom` | `geometry(MultiPolygon,4326)` | sí |  |  |  |

## `shared.pecuario`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `integer` | NO |  | ✔ |  |
| 2 | `nombre` | `text` | NO |  |  |  |
| 3 | `grupo` | `text` | NO |  |  |  |

## `shared.provincia`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `integer` | NO |  | ✔ |  |
| 2 | `codigo_ine` | `character varying(4)` | NO |  |  |  |
| 3 | `id_departamento` | `integer` | NO |  |  |  |
| 4 | `nombre` | `character varying(100)` | NO |  |  |  |

