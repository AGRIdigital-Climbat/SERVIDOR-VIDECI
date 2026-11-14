# Diccionario de datos — `edan`

## `edan.aprobaciones_edan`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_aprobacion` | `bigint` | NO | nextval('edan.aprobaciones_edan_id_ap... | ✔ |  |
| 2 | `id_edan` | `bigint` | NO |  |  | ✔ |
| 3 | `nivel` | `character varying(20)` | NO |  |  |  |
| 4 | `estado` | `character varying(20)` | NO | 'pendiente'::character varying |  |  |
| 5 | `observacion` | `text` | sí |  |  |  |
| 6 | `id_usuario_ultima_accion` | `integer` | sí |  |  | ✔ |
| 7 | `fecha_ultima_accion` | `timestamp without time zone` | sí | CURRENT_TIMESTAMP |  |  |
| 8 | `id_usuario_aprobacion` | `integer` | sí |  |  | ✔ |
| 9 | `fecha_aprobacion` | `timestamp without time zone` | sí |  |  |  |
| 10 | `id_usuario_devolucion` | `integer` | sí |  |  | ✔ |
| 11 | `fecha_devolucion` | `timestamp without time zone` | sí |  |  |  |

## `edan.dispositivo_sync`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_dispositivo` | `uuid` | NO |  | ✔ |  |
| 2 | `id_usuario` | `integer` | sí |  |  |  |
| 3 | `watermark_aplicado` | `timestamp with time zone` | sí |  |  |  |
| 4 | `ack_en` | `timestamp with time zone` | NO | now() |  |  |
| 5 | `fecha_registro` | `timestamp with time zone` | NO | now() |  |  |

## `edan.edan`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_edan` | `bigint` | NO | nextval('edan.edan_id_edan_seq'::regc... | ✔ |  |
| 2 | `codigo_edan` | `character varying(30)` | sí |  |  |  |
| 3 | `id_departamento` | `integer` | sí |  |  |  |
| 4 | `id_municipio` | `integer` | sí |  |  |  |
| 5 | `fecha_llenado` | `date` | sí |  |  |  |
| 6 | `fecha_evento` | `date` | sí |  |  |  |
| 7 | `hora_evento` | `time without time zone` | sí |  |  |  |
| 8 | `total_poblacion_afectada` | `integer` | sí | 0 |  |  |
| 9 | `total_familias_afectadas` | `integer` | sí | 0 |  |  |
| 10 | `total_familias_damnificadas` | `integer` | sí | 0 |  |  |
| 11 | `fecha_creacion` | `timestamp without time zone` | sí | CURRENT_TIMESTAMP |  |  |
| 12 | `fecha_modificacion` | `timestamp without time zone` | sí | CURRENT_TIMESTAMP |  |  |
| 13 | `id_provincia` | `integer` | sí |  |  | ✔ |
| 14 | `id_tipo_evento` | `integer` | sí |  |  | ✔ |
| 15 | `id_estado` | `integer` | NO | 1 |  | ✔ |
| 16 | `pendiente_eliminacion` | `boolean` | NO | false |  |  |
| 17 | `pendiente_actualizacion` | `boolean` | NO | false |  |  |
| 18 | `id_usuario_alcalde` | `integer` | sí |  |  | ✔ |
| 19 | `id_usuario_ugr` | `integer` | sí |  |  | ✔ |
| 20 | `id_local` | `character varying(64)` | sí |  |  |  |
| 21 | `procedencia` | `character varying(20)` | NO | 'sistema'::character varying |  |  |
| 22 | `origen_id` | `character varying(100)` | sí |  |  |  |
| 23 | `id_importacion` | `bigint` | sí |  |  | ✔ |
| 24 | `uuid_edan` | `uuid` | NO |  |  |  |
| 25 | `version` | `integer` | NO | 1 |  |  |

## `edan.edan_importacion_log`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_importacion` | `bigint` | NO | nextval('edan.edan_importacion_log_id... | ✔ |  |
| 2 | `nombre_archivo` | `character varying(255)` | NO |  |  |  |
| 3 | `procedencia` | `character varying(20)` | NO | 'excel_legacy'::character varying |  |  |
| 4 | `id_usuario` | `integer` | sí |  |  | ✔ |
| 5 | `fecha_importacion` | `timestamp without time zone` | sí | CURRENT_TIMESTAMP |  |  |
| 6 | `filas_procesadas` | `integer` | NO | 0 |  |  |
| 7 | `filas_insertadas` | `integer` | NO | 0 |  |  |
| 8 | `filas_actualizadas` | `integer` | NO | 0 |  |  |
| 9 | `filas_omitidas` | `integer` | NO | 0 |  |  |
| 10 | `errores` | `integer` | NO | 0 |  |  |
| 11 | `detalle` | `jsonb` | NO | '[]'::jsonb |  |  |

## `edan.edan_localidades`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_edan_localidad` | `integer` | NO | nextval('edan.edan_localidades_id_eda... | ✔ |  |
| 2 | `id_edan` | `bigint` | sí |  |  | ✔ |
| 3 | `localidad` | `text` | NO | ''::character varying |  |  |
| 4 | `grup_poblacion` | `boolean` | NO | false |  |  |
| 5 | `grup_salud` | `boolean` | NO | false |  |  |
| 6 | `grup_infraestructura` | `boolean` | NO | false |  |  |
| 7 | `grup_servicios` | `boolean` | NO | false |  |  |
| 8 | `grup_educacion` | `boolean` | NO | false |  |  |
| 9 | `grup_vivienda` | `boolean` | NO | false |  |  |
| 10 | `grup_agropecuario` | `boolean` | NO | false |  |  |
| 11 | `grup_proteccion` | `boolean` | NO | false |  |  |
| 12 | `grup_necesidades` | `boolean` | NO | false |  |  |
| 13 | `id_tipo_localidad` | `integer` | sí |  |  | ✔ |
| 14 | `id_edan_localidad_estado` | `integer` | sí |  |  | ✔ |
| 15 | `id_tipo_evento` | `integer` | sí |  |  | ✔ |
| 16 | `id_departamento` | `integer` | sí |  |  | ✔ |
| 17 | `id_provincia` | `integer` | sí |  |  | ✔ |
| 18 | `id_municipio` | `integer` | sí |  |  | ✔ |
| 19 | `fecha_llenado` | `date` | sí |  |  |  |
| 20 | `fecha_evento` | `date` | sí |  |  |  |
| 21 | `hora_evento` | `time without time zone` | sí |  |  |  |
| 22 | `total_poblacion_afectada` | `integer` | NO | 0 |  |  |
| 23 | `total_familias_afectadas` | `integer` | NO | 0 |  |  |
| 24 | `total_familias_damnificadas` | `integer` | NO | 0 |  |  |
| 25 | `id_local` | `character varying(64)` | sí |  |  |  |
| 26 | `id_usuario` | `integer` | sí |  |  | ✔ |
| 27 | `fecha_modificacion` | `timestamp without time zone` | sí | CURRENT_TIMESTAMP |  |  |
| 28 | `pendiente_actualizacion` | `boolean` | NO | false |  |  |
| 29 | `pendiente_eliminacion` | `boolean` | NO | false |  |  |
| 30 | `imp_impacto_poblacion` | `boolean` | sí | false |  |  |
| 31 | `imp_salud_establecimientos` | `boolean` | sí | false |  |  |
| 32 | `imp_danos_viales` | `boolean` | sí | false |  |  |
| 33 | `imp_danos_infra_publica` | `boolean` | sí | false |  |  |
| 34 | `imp_servicios_basicos` | `boolean` | sí | false |  |  |
| 35 | `imp_unidades_educativas` | `boolean` | sí | false |  |  |
| 36 | `imp_danos_vivienda` | `boolean` | sí | false |  |  |
| 37 | `imp_danos_agricultura` | `boolean` | sí | false |  |  |
| 38 | `imp_danos_pecuarios` | `boolean` | sí | false |  |  |
| 39 | `imp_infra_productiva` | `boolean` | sí | false |  |  |
| 40 | `imp_primera_respuesta` | `boolean` | sí | false |  |  |
| 41 | `imp_necesidad_salud` | `boolean` | sí | false |  |  |
| 42 | `imp_necesidad_humanitaria` | `boolean` | sí | false |  |  |
| 43 | `procedencia` | `character varying(20)` | NO | 'sistema'::character varying |  |  |
| 44 | `origen_id` | `character varying(100)` | sí |  |  |  |
| 45 | `id_importacion` | `bigint` | sí |  |  | ✔ |
| 46 | `uuid_edan_localidad` | `uuid` | NO |  |  |  |
| 47 | `version` | `integer` | NO | 1 |  |  |
| 48 | `uuid_edan` | `uuid` | sí |  |  | ✔ |
| 49 | `imp_proteccion` | `boolean` | NO | false |  |  |

## `edan.edan_localidades_danos_agricultura`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_dano_agricultura` | `integer` | NO | nextval('edan.edan_localidades_danos_... | ✔ |  |
| 2 | `id_edan_localidad` | `bigint` | NO |  |  | ✔ |
| 3 | `tipo_cultivo` | `character varying(200)` | NO | ''::character varying |  |  |
| 4 | `id_cultivo` | `integer` | sí |  |  | ✔ |
| 5 | `hectareas_afectadas` | `integer` | NO | 0 |  |  |
| 6 | `hectareas_perdidas` | `integer` | NO | 0 |  |  |
| 7 | `necesidades_inmediatas` | `text` | NO | ''::text |  |  |
| 8 | `observaciones` | `text` | NO | ''::text |  |  |
| 9 | `fotografia` | `character varying(500)` | sí |  |  |  |
| 10 | `coordenada_lat` | `numeric(10,8)` | sí |  |  |  |
| 11 | `coordenada_lon` | `numeric(11,8)` | sí |  |  |  |
| 12 | `id_seccion` | `character varying(50)` | sí |  |  |  |
| 13 | `fecha_modificacion` | `timestamp with time zone` | NO | now() |  |  |
| 14 | `uuid_registro` | `uuid` | NO |  |  |  |
| 15 | `version` | `integer` | NO | 1 |  |  |
| 16 | `uuid_edan_localidad` | `uuid` | NO |  |  | ✔ |

## `edan.edan_localidades_danos_infra_publica`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_dano_infra` | `integer` | NO | nextval('edan.edan_localidades_danos_... | ✔ |  |
| 2 | `id_edan_localidad` | `bigint` | NO |  |  | ✔ |
| 3 | `comunidad` | `character varying(200)` | NO | ''::character varying |  |  |
| 4 | `tipo_estructura` | `character varying(200)` | NO | ''::character varying |  |  |
| 5 | `dano_parcial` | `boolean` | NO | false |  |  |
| 6 | `dano_total` | `boolean` | NO | false |  |  |
| 7 | `observaciones` | `text` | NO | ''::text |  |  |
| 8 | `fotografia` | `character varying(500)` | sí |  |  |  |
| 9 | `coordenada_lat` | `numeric(10,8)` | sí |  |  |  |
| 10 | `coordenada_lon` | `numeric(11,8)` | sí |  |  |  |
| 11 | `id_seccion` | `character varying(50)` | sí |  |  |  |
| 12 | `fecha_modificacion` | `timestamp with time zone` | NO | now() |  |  |
| 13 | `uuid_registro` | `uuid` | NO |  |  |  |
| 14 | `version` | `integer` | NO | 1 |  |  |
| 15 | `uuid_edan_localidad` | `uuid` | NO |  |  | ✔ |

## `edan.edan_localidades_danos_pecuario`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_dano_pecuario` | `integer` | NO | nextval('edan.edan_localidades_danos_... | ✔ |  |
| 2 | `id_edan_localidad` | `bigint` | NO |  |  | ✔ |
| 3 | `especie` | `character varying(100)` | NO | ''::character varying |  |  |
| 4 | `id_especie` | `integer` | sí |  |  | ✔ |
| 5 | `raza` | `character varying(100)` | NO | ''::character varying |  |  |
| 6 | `animales_afectados` | `integer` | NO | 0 |  |  |
| 7 | `animales_muertos` | `integer` | NO | 0 |  |  |
| 8 | `necesidades_inmediatas` | `text` | NO | ''::text |  |  |
| 9 | `fotografia` | `character varying(500)` | sí |  |  |  |
| 10 | `coordenada_lat` | `numeric(10,8)` | sí |  |  |  |
| 11 | `coordenada_lon` | `numeric(11,8)` | sí |  |  |  |
| 12 | `id_seccion` | `character varying(50)` | sí |  |  |  |
| 13 | `fecha_modificacion` | `timestamp with time zone` | NO | now() |  |  |
| 14 | `uuid_registro` | `uuid` | NO |  |  |  |
| 15 | `version` | `integer` | NO | 1 |  |  |
| 16 | `uuid_edan_localidad` | `uuid` | NO |  |  | ✔ |

## `edan.edan_localidades_danos_viales`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_dano_vial` | `integer` | NO | nextval('edan.edan_localidades_danos_... | ✔ |  |
| 2 | `id_edan_localidad` | `bigint` | NO |  |  | ✔ |
| 3 | `tramo` | `character varying(200)` | NO | ''::character varying |  |  |
| 4 | `dano_parcial` | `boolean` | NO | false |  |  |
| 5 | `dano_total` | `boolean` | NO | false |  |  |
| 6 | `km_danio` | `numeric(10,2)` | NO | 0 |  |  |
| 7 | `necesidades_inmediatas` | `text` | NO | ''::text |  |  |
| 8 | `observaciones` | `text` | NO | ''::text |  |  |
| 9 | `via` | `boolean` | NO | false |  |  |
| 10 | `puente` | `boolean` | NO | false |  |  |
| 11 | `fotografia` | `character varying(500)` | sí |  |  |  |
| 12 | `coordenada_lat` | `numeric(10,8)` | sí |  |  |  |
| 13 | `coordenada_lon` | `numeric(11,8)` | sí |  |  |  |
| 14 | `id_seccion` | `character varying(50)` | sí |  |  |  |
| 15 | `fecha_modificacion` | `timestamp with time zone` | NO | now() |  |  |
| 16 | `uuid_registro` | `uuid` | NO |  |  |  |
| 17 | `version` | `integer` | NO | 1 |  |  |
| 18 | `uuid_edan_localidad` | `uuid` | NO |  |  | ✔ |

## `edan.edan_localidades_danos_vivienda`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_dano_vivienda` | `integer` | NO | nextval('edan.edan_localidades_danos_... | ✔ |  |
| 2 | `id_edan_localidad` | `bigint` | NO |  |  | ✔ |
| 3 | `comunidad` | `character varying(200)` | NO | ''::character varying |  |  |
| 4 | `dano_parcial` | `integer` | NO | 0 |  |  |
| 5 | `dano_total` | `integer` | NO | 0 |  |  |
| 6 | `necesidades_inmediatas` | `text` | NO | ''::text |  |  |
| 7 | `observaciones` | `text` | NO | ''::text |  |  |
| 8 | `fotografia` | `character varying(500)` | sí |  |  |  |
| 9 | `coordenada_lat` | `numeric(10,8)` | sí |  |  |  |
| 10 | `coordenada_lon` | `numeric(11,8)` | sí |  |  |  |
| 11 | `id_seccion` | `character varying(50)` | sí |  |  |  |
| 12 | `fecha_modificacion` | `timestamp with time zone` | NO | now() |  |  |
| 13 | `uuid_registro` | `uuid` | NO |  |  |  |
| 14 | `version` | `integer` | NO | 1 |  |  |
| 15 | `uuid_edan_localidad` | `uuid` | NO |  |  | ✔ |

## `edan.edan_localidades_estado`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_edan_localidad_estado` | `integer` | NO |  | ✔ |  |
| 2 | `nombre` | `character varying(50)` | NO |  |  |  |
| 3 | `descripcion` | `text` | sí |  |  |  |
| 4 | `orden` | `integer` | NO | 0 |  |  |

## `edan.edan_localidades_impacto_poblacion`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_edan_localidad` | `bigint` | NO |  |  | ✔ |
| 2 | `fallecidos` | `integer` | NO | 0 |  |  |
| 3 | `heridos` | `integer` | NO | 0 |  |  |
| 4 | `desaparecidos` | `integer` | NO | 0 |  |  |
| 5 | `observaciones` | `text` | NO | ''::text |  |  |
| 6 | `id_impacto_poblacion` | `integer` | NO | nextval('edan.edan_localidades_impact... | ✔ |  |
| 7 | `id_seccion` | `character varying(50)` | sí |  |  |  |
| 8 | `id_grupo_etario` | `integer` | NO |  |  | ✔ |
| 9 | `fecha_modificacion` | `timestamp with time zone` | NO | now() |  |  |
| 10 | `uuid_registro` | `uuid` | NO |  |  |  |
| 11 | `version` | `integer` | NO | 1 |  |  |
| 12 | `uuid_edan_localidad` | `uuid` | NO |  |  | ✔ |

## `edan.edan_localidades_infra_productiva`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_infra_productiva` | `integer` | NO | nextval('edan.edan_localidades_infra_... | ✔ |  |
| 2 | `id_edan_localidad` | `bigint` | NO |  |  | ✔ |
| 3 | `tipo` | `character varying(200)` | NO | ''::character varying |  |  |
| 4 | `dano_parcial` | `integer` | NO | 0 |  |  |
| 5 | `dano_total` | `integer` | NO | 0 |  |  |
| 6 | `fotografia` | `character varying(500)` | sí |  |  |  |
| 7 | `coordenada_lat` | `numeric(10,8)` | sí |  |  |  |
| 8 | `coordenada_lon` | `numeric(11,8)` | sí |  |  |  |
| 9 | `id_seccion` | `character varying(50)` | sí |  |  |  |
| 10 | `fecha_modificacion` | `timestamp with time zone` | NO | now() |  |  |
| 11 | `uuid_registro` | `uuid` | NO |  |  |  |
| 12 | `version` | `integer` | NO | 1 |  |  |
| 13 | `uuid_edan_localidad` | `uuid` | NO |  |  | ✔ |

## `edan.edan_localidades_necesidades_humanitarias`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_edan_localidad` | `bigint` | NO |  | ✔ | ✔ |
| 2 | `alimentos` | `boolean` | NO | false |  |  |
| 3 | `refugio_vivienda` | `boolean` | NO | false |  |  |
| 4 | `ropa_cama` | `boolean` | NO | false |  |  |
| 5 | `articulos_higiene` | `boolean` | NO | false |  |  |
| 6 | `articulos_cocina` | `boolean` | NO | false |  |  |
| 7 | `prendas_vestir` | `boolean` | NO | false |  |  |
| 8 | `herramientas` | `boolean` | NO | false |  |  |
| 9 | `almacenamiento_agua` | `boolean` | NO | false |  |  |
| 10 | `banos` | `boolean` | NO | false |  |  |
| 11 | `obs_alimentos` | `text` | NO | ''::text |  |  |
| 12 | `obs_refugio_vivienda` | `text` | NO | ''::text |  |  |
| 13 | `obs_ropa_cama` | `text` | NO | ''::text |  |  |
| 14 | `obs_articulos_higiene` | `text` | NO | ''::text |  |  |
| 15 | `obs_articulos_cocina` | `text` | NO | ''::text |  |  |
| 16 | `obs_prendas_vestir` | `text` | NO | ''::text |  |  |
| 17 | `obs_herramientas` | `text` | NO | ''::text |  |  |
| 18 | `obs_almacenamiento_agua` | `text` | NO | ''::text |  |  |
| 19 | `obs_banos` | `text` | NO | ''::text |  |  |
| 20 | `id_seccion` | `character varying(50)` | sí |  |  |  |
| 21 | `fecha_modificacion` | `timestamp with time zone` | NO | now() |  |  |
| 22 | `uuid_registro` | `uuid` | NO |  |  |  |
| 23 | `version` | `integer` | NO | 1 |  |  |
| 24 | `uuid_edan_localidad` | `uuid` | NO |  |  | ✔ |

## `edan.edan_localidades_primera_respuesta`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_edan_localidad` | `bigint` | NO |  | ✔ | ✔ |
| 2 | `busqueda` | `boolean` | NO | false |  |  |
| 3 | `salvamento` | `boolean` | NO | false |  |  |
| 4 | `evacuacion` | `boolean` | NO | false |  |  |
| 5 | `observaciones` | `text` | NO | ''::text |  |  |
| 6 | `id_seccion` | `character varying(50)` | sí |  |  |  |
| 7 | `fecha_modificacion` | `timestamp with time zone` | NO | now() |  |  |
| 8 | `uuid_registro` | `uuid` | NO |  |  |  |
| 9 | `version` | `integer` | NO | 1 |  |  |
| 10 | `uuid_edan_localidad` | `uuid` | NO |  |  | ✔ |

## `edan.edan_localidades_proteccion`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_edan_localidad` | `bigint` | NO |  |  | ✔ |
| 2 | `id_grupo_vulnerable` | `integer` | NO | nextval('edan.edan_localidades_protec... | ✔ |  |
| 3 | `grupo` | `character varying(50)` | NO | ''::character varying |  |  |
| 4 | `mujeres` | `integer` | NO | 0 |  |  |
| 5 | `hombres` | `integer` | NO | 0 |  |  |
| 6 | `apoyo_psicologico` | `boolean` | sí |  |  |  |
| 7 | `reposicion_documentos` | `boolean` | sí |  |  |  |
| 8 | `observaciones` | `text` | NO | ''::text |  |  |
| 9 | `total` | `integer` | NO | 0 |  |  |
| 10 | `id_grupo_vulnerable_catalogo` | `integer` | NO |  |  | ✔ |
| 11 | `id_seccion` | `character varying(50)` | sí |  |  |  |
| 12 | `fecha_modificacion` | `timestamp with time zone` | NO | now() |  |  |
| 13 | `uuid_registro` | `uuid` | NO |  |  |  |
| 14 | `version` | `integer` | NO | 1 |  |  |
| 15 | `uuid_edan_localidad` | `uuid` | NO |  |  | ✔ |

## `edan.edan_localidades_salud_establecimientos`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_establecimiento_salud` | `integer` | NO | nextval('edan.edan_localidades_salud_... | ✔ |  |
| 2 | `id_edan_localidad` | `bigint` | NO |  |  | ✔ |
| 3 | `nombre_establecimiento` | `character varying(200)` | NO | ''::character varying |  |  |
| 4 | `comunidad` | `character varying(200)` | NO | ''::character varying |  |  |
| 5 | `nivel_atencion` | `character varying(50)` | NO | ''::character varying |  |  |
| 6 | `dano_parcial` | `boolean` | NO | false |  |  |
| 7 | `dano_total` | `boolean` | NO | false |  |  |
| 8 | `medicos_afectados` | `integer` | NO | 0 |  |  |
| 9 | `enfermeras_afectadas` | `integer` | NO | 0 |  |  |
| 10 | `otros_afectados` | `integer` | NO | 0 |  |  |
| 11 | `fotografia` | `character varying(500)` | sí |  |  |  |
| 12 | `coordenada_lat` | `numeric(10,8)` | sí |  |  |  |
| 13 | `coordenada_lon` | `numeric(11,8)` | sí |  |  |  |
| 14 | `id_seccion` | `character varying(50)` | sí |  |  |  |
| 15 | `fecha_modificacion` | `timestamp with time zone` | NO | now() |  |  |
| 16 | `uuid_registro` | `uuid` | NO |  |  |  |
| 17 | `version` | `integer` | NO | 1 |  |  |
| 18 | `uuid_edan_localidad` | `uuid` | NO |  |  | ✔ |

## `edan.edan_localidades_salud_necesidades`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_edan_localidad` | `bigint` | NO |  | ✔ | ✔ |
| 2 | `numero_personas` | `integer` | NO | 0 |  |  |
| 3 | `otras_necesidades` | `text` | NO | ''::text |  |  |
| 4 | `observaciones` | `text` | NO | ''::text |  |  |
| 5 | `id_seccion` | `character varying(50)` | sí |  |  |  |
| 6 | `fecha_modificacion` | `timestamp with time zone` | NO | now() |  |  |
| 7 | `uuid_registro` | `uuid` | NO |  |  |  |
| 8 | `version` | `integer` | NO | 1 |  |  |
| 9 | `uuid_edan_localidad` | `uuid` | NO |  |  | ✔ |

## `edan.edan_localidades_servicios_basicos`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_servicio_basico` | `integer` | NO | nextval('edan.edan_localidades_servic... | ✔ |  |
| 2 | `id_edan_localidad` | `bigint` | NO |  |  | ✔ |
| 3 | `tipo` | `character varying(50)` | NO |  |  |  |
| 4 | `dano_parcial` | `boolean` | NO | false |  |  |
| 5 | `dano_total` | `boolean` | NO | false |  |  |
| 6 | `necesidades_inmediatas` | `text` | NO | ''::text |  |  |
| 7 | `observaciones` | `text` | NO | ''::text |  |  |
| 8 | `fotografia` | `character varying(500)` | sí |  |  |  |
| 9 | `coordenada_lat` | `numeric(10,8)` | sí |  |  |  |
| 10 | `coordenada_lon` | `numeric(11,8)` | sí |  |  |  |
| 11 | `id_seccion` | `character varying(50)` | sí |  |  |  |
| 12 | `fecha_modificacion` | `timestamp with time zone` | NO | now() |  |  |
| 13 | `uuid_registro` | `uuid` | NO |  |  |  |
| 14 | `version` | `integer` | NO | 1 |  |  |
| 15 | `uuid_edan_localidad` | `uuid` | NO |  |  | ✔ |

## `edan.edan_localidades_unidades_educativas`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_unidad_educativa` | `integer` | NO | nextval('edan.edan_localidades_unidad... | ✔ |  |
| 2 | `id_edan_localidad` | `bigint` | NO |  |  | ✔ |
| 3 | `nombre_establecimiento` | `character varying(200)` | NO | ''::character varying |  |  |
| 4 | `comunidad` | `character varying(200)` | NO | ''::character varying |  |  |
| 5 | `dano_parcial` | `boolean` | NO | false |  |  |
| 6 | `dano_total` | `boolean` | NO | false |  |  |
| 7 | `suspension_clases` | `boolean` | sí |  |  |  |
| 8 | `perdida_material` | `boolean` | sí |  |  |  |
| 9 | `funciona_albergue` | `boolean` | sí |  |  |  |
| 10 | `estudiantes` | `integer` | NO | 0 |  |  |
| 11 | `profesores` | `integer` | NO | 0 |  |  |
| 12 | `administrativos` | `integer` | NO | 0 |  |  |
| 13 | `observaciones` | `text` | NO | ''::text |  |  |
| 14 | `fotografia` | `character varying(500)` | sí |  |  |  |
| 15 | `coordenada_lat` | `numeric(10,8)` | sí |  |  |  |
| 16 | `coordenada_lon` | `numeric(11,8)` | sí |  |  |  |
| 17 | `id_seccion` | `character varying(50)` | sí |  |  |  |
| 18 | `fecha_modificacion` | `timestamp with time zone` | NO | now() |  |  |
| 19 | `uuid_registro` | `uuid` | NO |  |  |  |
| 20 | `version` | `integer` | NO | 1 |  |  |
| 21 | `uuid_edan_localidad` | `uuid` | NO |  |  | ✔ |

## `edan.edan_localidades_viviendas`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_vivienda` | `bigint` | NO | nextval('edan.edan_localidades_vivien... | ✔ |  |
| 2 | `id_dano_vivienda` | `bigint` | NO |  |  | ✔ |
| 3 | `uuid_registro` | `uuid` | NO | gen_random_uuid() |  |  |
| 4 | `uuid_dano_vivienda` | `uuid` | NO |  |  |  |
| 5 | `tipo_dano` | `character varying(10)` | NO |  |  |  |
| 6 | `coordenada_lat` | `numeric` | sí |  |  |  |
| 7 | `coordenada_lon` | `numeric` | sí |  |  |  |
| 8 | `version` | `integer` | NO | 1 |  |  |
| 9 | `fecha_modificacion` | `timestamp with time zone` | NO | now() |  |  |
| 10 | `fotografia` | `character varying(500)` | sí |  |  |  |

## `edan.estado_edan`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_estado` | `integer` | NO | nextval('edan.estado_edan_id_estado_s... | ✔ |  |
| 2 | `nombre` | `character varying(50)` | NO |  |  |  |
| 3 | `descripcion` | `text` | sí |  |  |  |
| 4 | `orden` | `integer` | NO | 0 |  |  |

## `edan.fotografias`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_fotografia` | `bigint` | NO | nextval('edan.fotografias_id_fotograf... | ✔ |  |
| 2 | `uuid_fotografia` | `uuid` | NO | gen_random_uuid() |  |  |
| 3 | `id_edan_localidad` | `bigint` | NO |  |  | ✔ |
| 4 | `tipo_entidad` | `character varying(50)` | NO |  |  |  |
| 5 | `uuid_registro` | `uuid` | NO |  |  |  |
| 6 | `ruta_archivo` | `character varying(500)` | NO |  |  |  |
| 7 | `sha256` | `character varying(64)` | sí |  |  |  |
| 8 | `mime_type` | `character varying(100)` | sí |  |  |  |
| 9 | `tamano_bytes` | `bigint` | sí |  |  |  |
| 10 | `fecha_creacion` | `timestamp with time zone` | NO | now() |  |  |
| 11 | `fecha_modificacion` | `timestamp with time zone` | NO | now() |  |  |
| 12 | `borrado_logico` | `boolean` | NO | false |  |  |

## `edan.grupo_etario`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_grupo_etario` | `integer` | NO |  | ✔ |  |
| 2 | `codigo` | `character varying(50)` | NO |  |  |  |
| 3 | `nombre` | `character varying(100)` | NO |  |  |  |
| 4 | `descripcion` | `text` | sí |  |  |  |
| 5 | `orden` | `integer` | NO | 0 |  |  |
| 6 | `activo` | `boolean` | NO | true |  |  |

## `edan.grupo_vulnerable`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_grupo_vulnerable` | `integer` | NO | nextval('edan.grupo_vulnerable_id_gru... | ✔ |  |
| 2 | `codigo` | `character varying(50)` | NO |  |  |  |
| 3 | `nombre` | `character varying(100)` | NO |  |  |  |
| 4 | `descripcion` | `text` | sí |  |  |  |
| 5 | `orden` | `integer` | NO | 0 |  |  |
| 6 | `activo` | `boolean` | NO | true |  |  |

## `edan.registro_borrado`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id` | `uuid` | NO | gen_random_uuid() | ✔ |  |
| 2 | `tabla` | `character varying(60)` | NO |  |  |  |
| 3 | `id_registro` | `uuid` | NO |  |  |  |
| 4 | `clave_legacy` | `text` | sí |  |  |  |
| 5 | `borrado_en` | `timestamp with time zone` | NO | now() |  |  |
| 6 | `id_usuario` | `integer` | sí |  |  |  |

## `edan.tipo_evento`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_tipo_evento` | `integer` | NO | nextval('edan.catalogo_tipo_evento_id... | ✔ |  |
| 2 | `nombre` | `character varying(50)` | NO |  |  |  |
| 3 | `descripcion` | `text` | sí |  |  |  |
| 4 | `grupo` | `character varying(60)` | sí |  |  |  |
| 5 | `categoria` | `character varying(60)` | sí |  |  |  |

## `edan.tipo_localidad`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_tipo_localidad` | `integer` | NO |  | ✔ |  |
| 2 | `nombre` | `character varying(50)` | NO |  |  |  |
| 3 | `descripcion` | `text` | sí |  |  |  |
| 4 | `orden` | `integer` | NO | 0 |  |  |

