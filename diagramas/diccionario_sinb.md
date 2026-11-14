# Diccionario de datos — `sinb`

## `sinb.agregado_satelital`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `uuid` | NO | gen_random_uuid() | ✔ |  |
| 2 | `id_escena_satelital` | `uuid` | NO |  |  | ✔ |
| 3 | `codigo_comunidad` | `text` | NO |  |  | ✔ |
| 4 | `ndvi_promedio` | `numeric(5,4)` | sí |  |  |  |
| 5 | `ndvi_min` | `numeric(5,4)` | sí |  |  |  |
| 6 | `ndvi_max` | `numeric(5,4)` | sí |  |  |  |
| 7 | `ndvi_desviacion` | `numeric(5,4)` | sí |  |  |  |
| 8 | `pixeles_totales` | `integer` | sí |  |  |  |
| 9 | `pixeles_validos` | `integer` | sí |  |  |  |
| 10 | `fecha_proceso` | `timestamp with time zone` | NO | now() |  |  |

## `sinb.avisos`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `uuid` | NO | gen_random_uuid() | ✔ |  |
| 2 | `codigo` | `character varying(50)` | NO |  |  |  |
| 3 | `id_categoria` | `uuid` | NO |  |  | ✔ |
| 4 | `codigo_comunidad` | `text` | NO |  |  | ✔ |
| 5 | `id_municipio` | `integer` | NO |  |  | ✔ |
| 6 | `mensaje` | `text` | NO |  |  |  |
| 7 | `fecha_emision` | `timestamp with time zone` | NO | now() |  |  |
| 8 | `vigencia_horas` | `integer` | NO | 24 |  |  |
| 9 | `fecha_vencimiento` | `timestamp with time zone` | NO |  |  |  |
| 10 | `estado` | `sinb.estado_registro` | NO | 'ACTIVO'::sinb.estado_registro |  |  |
| 11 | `id_usuario_subio` | `integer` | sí |  |  | ✔ |
| 12 | `id_aviso_off` | `character varying(36)` | sí |  |  |  |
| 13 | `texto_observador` | `text` | sí |  |  |  |

## `sinb.caracteristica`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `uuid` | NO | gen_random_uuid() | ✔ |  |
| 2 | `id_indicador_natural` | `uuid` | NO |  |  | ✔ |
| 3 | `caracteristica` | `text` | NO |  |  |  |
| 4 | `estado` | `sinb.estado_registro` | NO | 'ACTIVO'::sinb.estado_registro |  |  |
| 5 | `creado_en` | `timestamp with time zone` | NO | now() |  |  |

## `sinb.categoria_pronostico`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `uuid` | NO | gen_random_uuid() | ✔ |  |
| 2 | `nombre` | `character varying(100)` | NO |  |  |  |
| 3 | `descripcion` | `text` | sí |  |  |  |
| 4 | `estado` | `sinb.estado_registro` | NO | 'ACTIVO'::sinb.estado_registro |  |  |

## `sinb.comportamiento`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `uuid` | NO | gen_random_uuid() | ✔ |  |
| 2 | `id_grupo` | `uuid` | sí |  |  | ✔ |
| 3 | `id_caracteristica` | `uuid` | NO |  |  | ✔ |
| 4 | `comportamiento` | `text` | NO |  |  |  |
| 5 | `estado` | `sinb.estado_registro` | NO | 'ACTIVO'::sinb.estado_registro |  |  |
| 6 | `creado_en` | `timestamp with time zone` | NO | now() |  |  |

## `sinb.escena_satelital`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `uuid` | NO | gen_random_uuid() | ✔ |  |
| 2 | `producto` | `character varying(50)` | NO | 'sentinel-2-l2a'::character varying |  |  |
| 3 | `escena_id` | `character varying(100)` | NO |  |  |  |
| 4 | `fecha_adquisicion` | `date` | NO |  |  |  |
| 5 | `fecha_proceso` | `timestamp with time zone` | NO | now() |  |  |
| 6 | `cobertura_nubes` | `numeric(5,2)` | sí |  |  |  |
| 7 | `huella` | `geometry(MultiPolygon,4326)` | sí |  |  |  |
| 8 | `path_archivo` | `text` | sí |  |  |  |
| 9 | `metadata` | `jsonb` | sí |  |  |  |
| 10 | `creado_en` | `timestamp with time zone` | NO | now() |  |  |

## `sinb.escenario`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `uuid` | NO | gen_random_uuid() | ✔ |  |
| 2 | `id_categoria` | `uuid` | NO |  |  | ✔ |
| 3 | `nombre` | `character varying(100)` | NO |  |  |  |
| 4 | `descripcion` | `text` | sí |  |  |  |
| 5 | `valor_min` | `numeric` | sí |  |  |  |
| 6 | `valor_max` | `numeric` | sí |  |  |  |
| 7 | `estado` | `sinb.estado_registro` | NO | 'ACTIVO'::sinb.estado_registro |  |  |

## `sinb.escenario_estacional`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_pronostico_largo_item` | `uuid` | NO |  | ✔ | ✔ |
| 2 | `id_escenario` | `uuid` | NO |  | ✔ | ✔ |
| 3 | `id_escenario_off` | `character varying(36)` | sí |  |  |  |
| 4 | `confianza` | `sinb.confianza_nivel` | sí |  |  |  |

## `sinb.grupo`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `uuid` | NO | gen_random_uuid() | ✔ |  |
| 2 | `codigo` | `character varying(20)` | NO |  |  |  |
| 3 | `nombre` | `text` | NO |  |  |  |
| 4 | `descripcion` | `text` | sí |  |  |  |
| 5 | `estado` | `sinb.estado_registro` | NO | 'ACTIVO'::sinb.estado_registro |  |  |
| 6 | `creado_en` | `timestamp with time zone` | NO | now() |  |  |
| 7 | `actualizado_en` | `timestamp with time zone` | NO | now() |  |  |

## `sinb.indicador_foto`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `uuid` | NO | gen_random_uuid() | ✔ |  |
| 2 | `id_indicador_natural` | `uuid` | NO |  |  | ✔ |
| 3 | `path_foto` | `text` | NO |  |  |  |
| 4 | `descripcion` | `text` | NO |  |  |  |
| 5 | `id_usuario_subio` | `integer` | NO |  |  | ✔ |
| 6 | `creado_en` | `timestamp with time zone` | NO | now() |  |  |
| 7 | `actualizado_en` | `timestamp with time zone` | NO | now() |  |  |

## `sinb.indicador_natural`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `uuid` | NO | gen_random_uuid() | ✔ |  |
| 2 | `codigo` | `character varying(20)` | NO |  |  |  |
| 3 | `nombre_cientifico` | `text` | NO |  |  |  |
| 4 | `nombre_comun` | `text` | sí |  |  |  |
| 5 | `id_grupo` | `uuid` | NO |  |  | ✔ |
| 6 | `descripcion` | `text` | sí |  |  |  |
| 7 | `requiere_consentimiento` | `boolean` | NO | false |  |  |
| 8 | `estado` | `sinb.estado_registro` | NO | 'ACTIVO'::sinb.estado_registro |  |  |
| 9 | `creado_en` | `timestamp with time zone` | NO | now() |  |  |
| 10 | `actualizado_en` | `timestamp with time zone` | NO | now() |  |  |

## `sinb.ndvi_procesamiento_log`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `uuid` | NO | gen_random_uuid() | ✔ |  |
| 2 | `fecha_proceso` | `date` | NO | CURRENT_DATE |  |  |
| 3 | `hora_inicio` | `timestamp with time zone` | NO | now() |  |  |
| 4 | `hora_fin` | `timestamp with time zone` | sí |  |  |  |
| 5 | `escenas_consultadas` | `integer` | sí | 0 |  |  |
| 6 | `escenas_descargadas` | `integer` | sí | 0 |  |  |
| 7 | `comunidades_procesadas` | `integer` | sí | 0 |  |  |
| 8 | `pixeles_procesados` | `bigint` | sí | 0 |  |  |
| 9 | `estado` | `character varying(20)` | sí | 'en_progreso'::character varying |  |  |
| 10 | `error_mensaje` | `text` | sí |  |  |  |
| 11 | `metadata` | `jsonb` | sí |  |  |  |
| 12 | `creado_en` | `timestamp with time zone` | NO | now() |  |  |

## `sinb.observador_indice`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `uuid` | NO | gen_random_uuid() | ✔ |  |
| 2 | `id_usuario` | `integer` | NO |  |  | ✔ |
| 3 | `id_indicador_natural` | `uuid` | NO |  |  | ✔ |
| 4 | `tipo` | `sinb.tipo_pronostico` | NO |  |  |  |
| 5 | `valor` | `numeric(5,2)` | sí |  |  |  |
| 6 | `fecha_calculo` | `date` | NO | CURRENT_DATE |  |  |

## `sinb.pronostico_corto`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `uuid` | NO | gen_random_uuid() | ✔ |  |
| 2 | `codigo` | `character varying(50)` | NO |  |  |  |
| 3 | `id_categoria` | `uuid` | NO |  |  | ✔ |
| 4 | `fecha_emision` | `date` | NO |  |  |  |
| 5 | `fecha_inicio` | `date` | NO |  |  |  |
| 6 | `fecha_fin` | `date` | NO |  |  |  |
| 7 | `texto_observador` | `text` | sí |  |  |  |
| 8 | `confianza` | `sinb.confianza_nivel` | sí |  |  |  |
| 9 | `estado` | `sinb.estado_validacion` | NO | 'EMITIDO'::sinb.estado_validacion |  |  |
| 10 | `creado_en` | `timestamp with time zone` | NO | now() |  |  |
| 11 | `id_pt_off` | `character varying(36)` | sí |  |  |  |
| 12 | `id_usuario_subio` | `integer` | sí |  |  | ✔ |
| 13 | `id_municipio` | `integer` | sí |  |  | ✔ |
| 14 | `es_ingesta` | `boolean` | NO | false |  |  |
| 15 | `codigo_comunidad` | `character varying(20)` | sí |  |  | ✔ |

## `sinb.pronostico_corto_observador`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_pronostico_corto` | `uuid` | NO |  | ✔ | ✔ |
| 2 | `id_usuario` | `integer` | NO |  | ✔ | ✔ |
| 3 | `confianza` | `sinb.confianza_nivel` | sí |  |  |  |
| 4 | `fecha_asignacion` | `timestamp with time zone` | NO | now() |  |  |

## `sinb.pronostico_diario_municipal`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `uuid` | NO | gen_random_uuid() | ✔ |  |
| 2 | `id_municipio` | `integer` | NO |  |  | ✔ |
| 3 | `fecha` | `date` | NO |  |  |  |
| 4 | `temp_max` | `numeric(5,1)` | sí |  |  |  |
| 5 | `temp_min` | `numeric(5,1)` | sí |  |  |  |
| 6 | `precipitacion_suma` | `numeric(6,1)` | sí |  |  |  |
| 7 | `precipitacion_prob_max` | `integer` | sí |  |  |  |
| 8 | `fuente` | `character varying(100)` | sí | 'open-meteo'::character varying |  |  |
| 9 | `creado_en` | `timestamp with time zone` | NO | now() |  |  |
| 10 | `actualizado_en` | `timestamp with time zone` | NO | now() |  |  |
| 11 | `sunrise` | `timestamp with time zone` | sí |  |  |  |
| 12 | `sunset` | `timestamp with time zone` | sí |  |  |  |
| 13 | `humedad_relativa_max` | `integer` | sí |  |  |  |
| 14 | `humedad_relativa_min` | `integer` | sí |  |  |  |
| 15 | `evapotranspiracion` | `numeric(5,2)` | sí |  |  |  |
| 16 | `viento_velocidad_max` | `numeric(5,1)` | sí |  |  |  |
| 17 | `viento_direccion` | `integer` | sí |  |  |  |
| 18 | `radiacion_solar` | `numeric(8,2)` | sí |  |  |  |
| 19 | `uv_index_max` | `numeric(3,1)` | sí |  |  |  |

## `sinb.pronostico_hourly_punto`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `uuid` | NO | gen_random_uuid() | ✔ |  |
| 2 | `latitud` | `numeric(9,6)` | NO |  |  |  |
| 3 | `longitud` | `numeric(9,6)` | NO |  |  |  |
| 4 | `fecha_hora` | `timestamp with time zone` | NO |  |  |  |
| 5 | `id_variable_climatica` | `uuid` | sí |  |  | ✔ |
| 6 | `valor` | `numeric` | sí |  |  |  |
| 7 | `unidad` | `character varying(50)` | sí |  |  |  |
| 8 | `id_municipio` | `integer` | sí |  |  | ✔ |
| 9 | `creado_en` | `timestamp with time zone` | NO | now() |  |  |
| 10 | `expira_en` | `timestamp with time zone` | NO | (now() + '24:00:00'::interval) |  |  |

## `sinb.pronostico_largo`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `uuid` | NO | gen_random_uuid() | ✔ |  |
| 2 | `codigo` | `character varying(50)` | NO |  |  |  |
| 3 | `fecha_emision` | `date` | NO | CURRENT_DATE |  |  |
| 4 | `periodo_inicio` | `date` | NO |  |  |  |
| 5 | `periodo_fin` | `date` | NO |  |  |  |
| 6 | `estado` | `sinb.estado_validacion` | NO | 'EMITIDO'::sinb.estado_validacion |  |  |
| 7 | `id_usuario_subio` | `integer` | sí |  |  | ✔ |
| 8 | `id_municipio` | `integer` | sí |  |  | ✔ |
| 9 | `texto_observador` | `text` | sí |  |  |  |
| 10 | `id_grupo` | `uuid` | NO |  |  | ✔ |
| 11 | `id_grupo` | `uuid` | NO |  |  | ✔ |
| 12 | `id_indicador_natural` | `uuid` | NO |  |  | ✔ |
| 13 | `id_indicador_natural` | `uuid` | NO |  |  | ✔ |
| 14 | `id_indicador_natural` | `uuid` | NO |  |  | ✔ |
| 15 | `id_caracteristica` | `uuid` | NO |  |  | ✔ |
| 16 | `id_caracteristica` | `uuid` | NO |  |  | ✔ |
| 17 | `id_caracteristica` | `uuid` | NO |  |  | ✔ |
| 18 | `id_comportamiento` | `uuid` | NO |  |  | ✔ |
| 19 | `id_comportamiento` | `uuid` | NO |  |  | ✔ |
| 20 | `latitud` | `numeric` | sí |  |  |  |
| 21 | `longitud` | `numeric` | sí |  |  |  |
| 22 | `altitud` | `numeric` | sí |  |  |  |
| 23 | `notas` | `text` | sí |  |  |  |
| 24 | `id_pe_off` | `character varying(36)` | sí |  |  |  |
| 25 | `es_ingesta` | `boolean` | NO | false |  |  |
| 26 | `creado_en` | `timestamp with time zone` | NO | now() |  |  |
| 27 | `actualizado_en` | `timestamp with time zone` | NO | now() |  |  |
| 28 | `codigo_comunidad` | `character varying(20)` | sí |  |  | ✔ |

## `sinb.pronostico_largo_item`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `uuid` | NO | gen_random_uuid() | ✔ |  |
| 2 | `id_pronostico_largo` | `uuid` | NO |  |  | ✔ |
| 3 | `id_categoria` | `uuid` | NO |  |  | ✔ |
| 4 | `metodo_validacion` | `character varying(50)` | sí |  |  |  |
| 5 | `id_regla_pronostica` | `integer` | sí |  |  |  |
| 6 | `ejecutar_en` | `timestamp with time zone` | sí |  |  |  |
| 7 | `fuente` | `character varying(200)` | sí |  |  |  |
| 8 | `orden` | `integer` | NO | 0 |  |  |
| 9 | `creado_en` | `timestamp with time zone` | NO | now() |  |  |
| 10 | `id_item_off` | `character varying(36)` | sí |  |  |  |

## `sinb.pronostico_largo_observador`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_pronostico_largo` | `uuid` | NO |  | ✔ | ✔ |
| 2 | `id_usuario` | `integer` | NO |  | ✔ | ✔ |
| 3 | `fecha_asignacion` | `timestamp with time zone` | NO | now() |  |  |
| 4 | `id_observador_off` | `character varying(36)` | sí |  |  |  |

## `sinb.pronostico_largo_recomendacion`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `uuid` | NO | gen_random_uuid() | ✔ |  |
| 2 | `id_pronostico_largo` | `uuid` | NO |  |  | ✔ |
| 3 | `creado_en` | `timestamp with time zone` | NO | now() |  |  |
| 4 | `id_recomendacion_off` | `character varying(36)` | sí |  |  |  |
| 5 | `nombre` | `text` | NO |  |  |  |

## `sinb.pronostico_minutely_cache`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `uuid` | NO | gen_random_uuid() | ✔ |  |
| 2 | `latitud` | `numeric(9,6)` | NO |  |  |  |
| 3 | `longitud` | `numeric(9,6)` | NO |  |  |  |
| 4 | `fecha_hora` | `timestamp with time zone` | NO |  |  |  |
| 5 | `precipitacion` | `numeric(5,2)` | sí |  |  |  |
| 6 | `temperatura` | `numeric(5,1)` | sí |  |  |  |
| 7 | `id_municipio` | `integer` | sí |  |  | ✔ |
| 8 | `creado_en` | `timestamp with time zone` | NO | now() |  |  |
| 9 | `expira_en` | `timestamp with time zone` | NO | (now() + '01:00:00'::interval) |  |  |

## `sinb.registro_borrado`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `uuid` | NO | gen_random_uuid() | ✔ |  |
| 2 | `tabla` | `text` | NO |  |  |  |
| 3 | `id_registro` | `uuid` | NO |  |  |  |
| 4 | `codigo` | `text` | sí |  |  |  |
| 5 | `id_off` | `text` | sí |  |  |  |
| 6 | `borrado_en` | `timestamp with time zone` | NO | now() |  |  |
| 7 | `id_usuario` | `integer` | sí |  |  | ✔ |

## `sinb.serie_ndvi_comunidad`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `uuid` | NO | gen_random_uuid() | ✔ |  |
| 2 | `codigo_comunidad` | `text` | NO |  |  | ✔ |
| 3 | `fecha` | `date` | NO |  |  |  |
| 4 | `ndvi_promedio` | `numeric(5,4)` | sí |  |  |  |
| 5 | `ndvi_anomalia` | `numeric(5,4)` | sí |  |  |  |
| 6 | `ndvi_percentil` | `integer` | sí |  |  |  |
| 7 | `estado_vegetacion` | `character varying(20)` | sí |  |  |  |
| 8 | `n_escenas` | `integer` | sí | 1 |  |  |
| 9 | `creado_en` | `timestamp with time zone` | NO | now() |  |  |
| 10 | `actualizado_en` | `timestamp with time zone` | NO | now() |  |  |

## `sinb.significado`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `uuid` | NO | gen_random_uuid() | ✔ |  |
| 2 | `id_grupo` | `uuid` | sí |  |  | ✔ |
| 3 | `id_comportamiento` | `uuid` | NO |  |  | ✔ |
| 4 | `significado` | `text` | NO |  |  |  |
| 5 | `categoria` | `text` | sí |  |  |  |
| 6 | `estado` | `sinb.estado_registro` | NO | 'ACTIVO'::sinb.estado_registro |  |  |
| 7 | `creado_en` | `timestamp with time zone` | NO | now() |  |  |

## `sinb.variable_climatica`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `uuid` | NO | gen_random_uuid() | ✔ |  |
| 2 | `codigo` | `character varying(20)` | NO |  |  |  |
| 3 | `nombre` | `character varying(100)` | NO |  |  |  |
| 4 | `unidad` | `character varying(50)` | NO |  |  |  |
| 5 | `descripcion` | `text` | sí |  |  |  |
| 6 | `estado` | `sinb.estado_registro` | NO | 'ACTIVO'::sinb.estado_registro |  |  |

## `sinb.verificacion_pronostico`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `uuid` | NO | gen_random_uuid() | ✔ |  |
| 2 | `id_pronostico_largo` | `uuid` | sí |  |  | ✔ |
| 3 | `id_pronostico_corto` | `uuid` | sí |  |  | ✔ |
| 4 | `id_variable_climatica` | `uuid` | sí |  |  | ✔ |
| 5 | `codigo_comunidad` | `text` | sí |  |  | ✔ |
| 6 | `acierto_categoria` | `boolean` | sí |  |  |  |
| 7 | `error_absoluto` | `numeric` | sí |  |  |  |
| 8 | `sesgo` | `numeric` | sí |  |  |  |
| 9 | `estado` | `character varying(20)` | NO | 'NO_VERIFICABLE'::character varying |  |  |
| 10 | `notas` | `text` | sí |  |  |  |
| 11 | `es_autoevaluada` | `boolean` | NO | true |  |  |
| 12 | `verificado_por` | `integer` | sí |  |  | ✔ |
| 13 | `fecha_verificacion` | `timestamp with time zone` | sí |  |  |  |
| 14 | `creado_en` | `timestamp with time zone` | NO | now() |  |  |

## `sinb.zona_geografica`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `uuid` | NO | gen_random_uuid() | ✔ |  |
| 2 | `codigo` | `character varying(10)` | NO |  |  |  |
| 3 | `nombre` | `character varying(100)` | NO |  |  |  |
| 4 | `descripcion` | `text` | sí |  |  |  |
| 5 | `estado` | `sinb.estado_registro` | NO | 'ACTIVO'::sinb.estado_registro |  |  |

