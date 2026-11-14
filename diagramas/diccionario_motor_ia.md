# Diccionario de datos — `motor_ia`

## `motor_ia.chunks`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `integer` | NO | nextval('motor_ia.chunks_id_seq'::reg... | ✔ |  |
| 2 | `documento_id` | `integer` | sí |  |  | ✔ |
| 3 | `contenido` | `text` | NO |  |  |  |
| 4 | `numeral` | `character varying(100)` | sí |  |  |  |
| 5 | `orden` | `integer` | sí |  |  |  |
| 6 | `embedding` | `vector(384)` | sí |  |  |  |

## `motor_ia.documentos`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `integer` | NO | nextval('motor_ia.documentos_id_seq':... | ✔ |  |
| 2 | `titulo` | `character varying(500)` | NO |  |  |  |
| 3 | `tipo_id` | `integer` | sí |  |  | ✔ |
| 4 | `fecha_publicacion` | `date` | sí |  |  |  |
| 5 | `archivo_path` | `character varying(500)` | sí |  |  |  |
| 6 | `num_paginas` | `integer` | sí |  |  |  |
| 7 | `contenido_completo` | `text` | sí |  |  |  |
| 8 | `metadatos` | `jsonb` | sí |  |  |  |
| 9 | `creado_en` | `timestamp without time zone` | sí | now() |  |  |

## `motor_ia.grupo_documentos`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `integer` | NO | nextval('motor_ia.grupo_documentos_id... | ✔ |  |
| 2 | `nombre` | `character varying(200)` | NO |  |  |  |
| 3 | `descripcion` | `text` | sí |  |  |  |
| 4 | `creado_en` | `timestamp without time zone` | sí | now() |  |  |

## `motor_ia.grupo_documentos_items`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `grupo_id` | `integer` | NO |  | ✔ | ✔ |
| 2 | `documento_id` | `integer` | NO |  | ✔ | ✔ |

## `motor_ia.proveedores_llm`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `integer` | NO | nextval('motor_ia.proveedores_llm_id_... | ✔ |  |
| 2 | `nombre` | `character varying(100)` | NO |  |  |  |
| 3 | `base_url` | `character varying(255)` | NO |  |  |  |
| 4 | `apikey` | `text` | sí |  |  |  |
| 5 | `modelo_base` | `character varying(150)` | NO |  |  |  |
| 6 | `estado_manual` | `boolean` | sí | true |  |  |
| 7 | `estado_modelo` | `boolean` | sí | false |  |  |
| 8 | `ultima_verificacion` | `timestamp without time zone` | sí |  |  |  |
| 9 | `fecha_creacion` | `timestamp without time zone` | sí | now() |  |  |
| 10 | `razonamiento_tokens` | `integer` | sí | 0 |  |  |

## `motor_ia.tipos_documento`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `integer` | NO | nextval('motor_ia.tipos_documento_id_... | ✔ |  |
| 2 | `nombre` | `character varying(100)` | NO |  |  |  |
| 3 | `prioridad` | `integer` | NO |  |  |  |
| 4 | `activo` | `boolean` | sí | true |  |  |

## `motor_ia.uso_embeddings`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `integer` | NO | nextval('motor_ia.uso_embeddings_id_s... | ✔ |  |
| 2 | `fecha` | `timestamp without time zone` | sí | now() |  |  |
| 3 | `proveedor` | `character varying(100)` | NO | 'google'::character varying |  |  |
| 4 | `modelo` | `character varying(150)` | NO |  |  |  |
| 5 | `tipo` | `character varying(30)` | NO | 'query'::character varying |  |  |
| 6 | `textos` | `integer` | NO | 0 |  |  |
| 7 | `tokens_prompt` | `integer` | NO | 0 |  |  |
| 8 | `tokens_total` | `integer` | NO | 0 |  |  |
| 9 | `dimension` | `integer` | sí |  |  |  |
| 10 | `exitoso` | `boolean` | NO | true |  |  |
| 11 | `tokens_estimados` | `boolean` | NO | false |  |  |
| 12 | `error` | `text` | sí |  |  |  |

## `motor_ia.uso_llm`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `integer` | NO | nextval('motor_ia.uso_llm_id_seq'::re... | ✔ |  |
| 2 | `fecha` | `timestamp without time zone` | sí | now() |  |  |
| 3 | `proveedor_id` | `integer` | sí |  |  | ✔ |
| 4 | `proveedor_nombre` | `character varying(100)` | sí |  |  |  |
| 5 | `modelo` | `character varying(150)` | sí |  |  |  |
| 6 | `tipo` | `character varying(30)` | sí | 'chat'::character varying |  |  |
| 7 | `tokens_prompt` | `integer` | sí | 0 |  |  |
| 8 | `tokens_completados` | `integer` | sí | 0 |  |  |
| 9 | `tokens_total` | `integer` | sí | 0 |  |  |
| 10 | `exitoso` | `boolean` | sí | true |  |  |

