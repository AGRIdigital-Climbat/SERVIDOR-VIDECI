# Diccionario de datos — `repositorio`

## `repositorio.documentos`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_documento` | `bigint` | NO | nextval('repositorio.documentos_id_do... | ✔ |  |
| 2 | `id_edan` | `bigint` | sí |  |  | ✔ |
| 3 | `id_tipo_documento` | `integer` | NO |  |  | ✔ |
| 4 | `nombre_original` | `character varying(255)` | NO |  |  |  |
| 5 | `path_archivo` | `character varying(500)` | NO |  |  |  |
| 6 | `tamano_bytes` | `integer` | NO |  |  |  |
| 7 | `hash_sha256` | `character(64)` | sí |  |  |  |
| 8 | `id_usuario_subio` | `integer` | NO |  |  | ✔ |
| 9 | `id_municipio` | `integer` | sí |  |  | ✔ |
| 10 | `fecha_subida` | `timestamp without time zone` | sí | now() |  |  |
| 11 | `activo` | `boolean` | sí | true |  |  |
| 12 | `observaciones` | `text` | sí |  |  |  |
| 13 | `id_departamento` | `integer` | sí |  |  | ✔ |
| 14 | `id_provincia` | `integer` | sí |  |  | ✔ |
| 15 | `fecha_documento` | `date` | sí |  |  |  |
| 16 | `nombre_documento` | `character varying(255)` | sí |  |  |  |
| 17 | `tiene_firma_digital` | `boolean` | NO | false |  |  |
| 18 | `resultado_firma` | `jsonb` | sí |  |  |  |
| 19 | `fecha_validacion_firma` | `timestamp without time zone` | sí |  |  |  |
| 20 | `id_evento_rida` | `integer` | sí |  |  | ✔ |

## `repositorio.tipo_documento`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_tipo_documento` | `integer` | NO | nextval('repositorio.tipo_documento_i... | ✔ |  |
| 2 | `codigo` | `character varying(50)` | NO |  |  |  |
| 3 | `nombre` | `character varying(100)` | NO |  |  |  |
| 4 | `descripcion` | `text` | sí |  |  |  |
| 5 | `orden` | `integer` | sí | 0 |  |  |
| 6 | `activo` | `boolean` | sí | true |  |  |
| 7 | `requiere_versionado` | `boolean` | sí | false |  |  |
| 8 | `extensiones_permitidas` | `character varying(50)` | sí | 'pdf'::character varying |  |  |
| 9 | `tamano_maximo_bytes` | `integer` | sí | 52428800 |  |  |

