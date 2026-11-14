# Diccionario de datos — `rida`

## `rida.almacen`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_almacen` | `integer` | NO | nextval('rida.almacen_id_almacen_seq'... | ✔ |  |
| 2 | `codigo` | `character varying(30)` | NO |  |  |  |
| 3 | `nombre` | `character varying(150)` | NO |  |  |  |
| 4 | `descripcion` | `text` | sí |  |  |  |
| 5 | `nivel` | `character varying(15)` | NO |  |  |  |
| 6 | `id_municipio` | `integer` | sí |  |  | ✔ |
| 7 | `id_departamento` | `integer` | sí |  |  | ✔ |
| 8 | `direccion` | `character varying(250)` | sí |  |  |  |
| 9 | `lat` | `numeric(10,7)` | sí |  |  |  |
| 10 | `lon` | `numeric(10,7)` | sí |  |  |  |
| 11 | `capacidad_m2` | `numeric(10,2)` | sí |  |  |  |
| 12 | `estado` | `character varying(15)` | NO | 'ACTIVO'::character varying |  |  |
| 13 | `id_responsable_operativo` | `integer` | sí |  |  | ✔ |
| 14 | `creado_por` | `integer` | sí |  |  | ✔ |
| 15 | `fecha_creacion` | `timestamp without time zone` | NO | now() |  |  |
| 16 | `fecha_modificacion` | `timestamp without time zone` | sí | now() |  |  |

## `rida.almacen_entrada`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_entrada` | `bigint` | NO | nextval('rida.almacen_entrada_id_entr... | ✔ |  |
| 2 | `nro_nea` | `character varying(30)` | NO |  |  |  |
| 3 | `id_almacen` | `integer` | NO |  |  | ✔ |
| 4 | `tipo` | `character varying(20)` | NO |  |  |  |
| 5 | `proveedor_donante` | `character varying(150)` | sí |  |  |  |
| 6 | `id_documento_soporte` | `bigint` | sí |  |  |  |
| 7 | `fecha_entrada` | `date` | NO |  |  |  |
| 8 | `hora_entrada` | `time without time zone` | sí |  |  |  |
| 9 | `id_usuario_registra` | `integer` | NO |  |  | ✔ |
| 10 | `id_usuario_verifica` | `integer` | sí |  |  | ✔ |
| 11 | `fecha_verificacion` | `timestamp without time zone` | sí |  |  |  |
| 12 | `conformidad` | `boolean` | sí |  |  |  |
| 13 | `estado` | `character varying(15)` | NO | 'REGISTRADA'::character varying |  |  |
| 14 | `observaciones` | `text` | sí |  |  |  |
| 15 | `motivo_anulacion` | `text` | sí |  |  |  |
| 16 | `anulado_por` | `integer` | sí |  |  | ✔ |
| 17 | `fecha_anulacion` | `timestamp without time zone` | sí |  |  |  |
| 18 | `fecha_creacion` | `timestamp without time zone` | NO | now() |  |  |
| 19 | `fecha_modificacion` | `timestamp without time zone` | sí | now() |  |  |
| 20 | `id_usuario_modifica` | `integer` | sí |  |  | ✔ |

## `rida.almacen_entrada_detalle`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_detalle_entrada` | `bigint` | NO | nextval('rida.almacen_entrada_detalle... | ✔ |  |
| 2 | `id_entrada` | `bigint` | NO |  |  | ✔ |
| 3 | `id_articulo` | `integer` | NO |  |  | ✔ |
| 4 | `cantidad` | `numeric(12,2)` | NO |  |  |  |
| 5 | `lote` | `character varying(40)` | sí |  |  |  |
| 6 | `fecha_vencimiento` | `date` | sí |  |  |  |
| 7 | `valor_unitario_bs` | `numeric(12,2)` | sí |  |  |  |
| 8 | `valor_total_bs` | `numeric(14,2)` | sí |  |  |  |
| 9 | `observaciones` | `character varying(250)` | sí |  |  |  |

## `rida.almacen_entrega_beneficiario_detalle`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_detalle_eb` | `bigint` | NO | nextval('rida.almacen_entrega_benefic... | ✔ |  |
| 2 | `id_entrega_beneficiario` | `bigint` | NO |  |  | ✔ |
| 3 | `id_articulo` | `integer` | NO |  |  | ✔ |
| 4 | `lote` | `character varying(40)` | sí |  |  |  |
| 5 | `fecha_vencimiento` | `date` | sí |  |  |  |
| 6 | `cantidad_entregada` | `numeric(12,2)` | NO |  |  |  |
| 7 | `fecha_creacion` | `timestamp without time zone` | sí | now() |  |  |

## `rida.almacen_entrega_evidencia_offline`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_evidencia_offline` | `bigint` | NO | nextval('rida.almacen_entrega_evidenc... | ✔ |  |
| 2 | `local_uuid` | `uuid` | NO |  |  |  |
| 3 | `local_uuid_evidencia` | `uuid` | NO |  |  |  |
| 4 | `id_entrega_beneficiario` | `bigint` | sí |  |  |  |
| 5 | `id_entrega` | `bigint` | sí |  |  |  |
| 6 | `id_almacen` | `integer` | sí |  |  |  |
| 7 | `tipo_evidencia` | `character varying(25)` | NO |  |  |  |
| 8 | `archivo_nombre` | `character varying(150)` | NO |  |  |  |
| 9 | `archivo_tipo_mime` | `character varying(50)` | NO |  |  |  |
| 10 | `archivo_tamano_bytes` | `bigint` | sí |  |  |  |
| 11 | `archivo_hash_sha256` | `character varying(64)` | NO |  |  |  |
| 12 | `ruta_local` | `text` | sí |  |  |  |
| 13 | `id_documento_servidor` | `bigint` | sí |  |  |  |
| 14 | `sync_status` | `character varying(15)` | NO | 'PENDIENTE'::character varying |  |  |
| 15 | `intentos_sincronizacion` | `integer` | sí | 0 |  |  |
| 16 | `ultimo_error` | `text` | sí |  |  |  |
| 17 | `fecha_captura` | `timestamp without time zone` | NO |  |  |  |
| 18 | `dispositivo_id` | `character varying(100)` | NO |  |  |  |

## `rida.almacen_movimiento`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_movimiento` | `bigint` | NO | nextval('rida.almacen_movimiento_id_m... | ✔ |  |
| 2 | `id_almacen` | `integer` | NO |  |  | ✔ |
| 3 | `id_articulo` | `integer` | NO |  |  | ✔ |
| 4 | `lote` | `character varying(40)` | sí |  |  |  |
| 5 | `fecha_vencimiento` | `date` | sí |  |  |  |
| 6 | `tipo_movimiento` | `character varying(15)` | NO |  |  |  |
| 7 | `cantidad_signed` | `numeric(12,2)` | NO |  |  |  |
| 8 | `cantidad_abs` | `numeric(12,2)` | NO |  |  |  |
| 9 | `referencia_tipo` | `character varying(15)` | NO |  |  |  |
| 10 | `referencia_id` | `bigint` | sí |  |  |  |
| 11 | `nro_documento` | `character varying(30)` | sí |  |  |  |
| 12 | `id_usuario` | `integer` | NO |  |  | ✔ |
| 13 | `fecha_movimiento` | `timestamp without time zone` | NO | now() |  |  |
| 14 | `observacion` | `character varying(500)` | sí |  |  |  |
| 15 | `fecha_creacion` | `timestamp without time zone` | sí | now() |  |  |

## `rida.almacen_solicitud`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_solicitud_salida` | `integer` | NO | nextval('rida.almacen_solicitud_id_so... | ✔ |  |
| 2 | `nro_solicitud` | `character varying(30)` | NO |  |  |  |
| 3 | `id_solicitud` | `integer` | sí |  |  | ✔ |
| 4 | `id_almacen` | `integer` | sí |  |  | ✔ |
| 5 | `id_municipio` | `integer` | sí |  |  | ✔ |
| 6 | `id_departamento` | `integer` | sí |  |  | ✔ |
| 7 | `tipo` | `character varying(20)` | NO |  |  |  |
| 8 | `motivo` | `text` | NO |  |  |  |
| 9 | `id_usuario_solicita` | `integer` | NO |  |  | ✔ |
| 10 | `id_usuario_autoriza` | `integer` | sí |  |  | ✔ |
| 11 | `fecha_solicitud` | `timestamp without time zone` | NO | now() |  |  |
| 12 | `fecha_autorizacion` | `timestamp without time zone` | sí |  |  |  |
| 13 | `estado` | `character varying(20)` | NO | 'SOLICITADA'::character varying |  |  |
| 14 | `motivo_rechazo` | `text` | sí |  |  |  |
| 15 | `observaciones` | `text` | sí |  |  |  |
| 16 | `fecha_modificacion` | `timestamp without time zone` | sí | now() |  |  |
| 17 | `id_usuario_modifica` | `integer` | sí |  |  | ✔ |

## `rida.almacen_solicitud_detalle`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_detalle_sol_salida` | `integer` | NO | nextval('rida.almacen_solicitud_detal... | ✔ |  |
| 2 | `id_solicitud_salida` | `integer` | NO |  |  | ✔ |
| 3 | `id_articulo` | `integer` | NO |  |  | ✔ |
| 4 | `cantidad_solicitada` | `numeric(12,2)` | NO |  |  |  |
| 5 | `cantidad_atendida` | `numeric(12,2)` | sí | 0 |  |  |
| 6 | `observaciones` | `character varying(250)` | sí |  |  |  |

## `rida.almacen_stock`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_stock` | `bigint` | NO | nextval('rida.almacen_stock_id_stock_... | ✔ |  |
| 2 | `id_almacen` | `integer` | NO |  |  | ✔ |
| 3 | `id_articulo` | `integer` | NO |  |  | ✔ |
| 4 | `lote` | `character varying(40)` | NO | ''::character varying |  |  |
| 5 | `fecha_vencimiento` | `date` | sí |  |  |  |
| 6 | `cantidad_disponible` | `numeric(12,2)` | NO | 0 |  |  |
| 7 | `stock_minimo` | `numeric(12,2)` | sí |  |  |  |
| 8 | `stock_maximo` | `numeric(12,2)` | sí |  |  |  |
| 9 | `costo_referencia_bs` | `numeric(12,2)` | sí |  |  |  |
| 10 | `fecha_ultima_actualizacion` | `timestamp without time zone` | NO | now() |  |  |
| 11 | `fecha_ultima_entrada` | `date` | sí |  |  |  |
| 12 | `fecha_ultima_salida` | `date` | sí |  |  |  |
| 13 | `fecha_creacion` | `timestamp without time zone` | sí | now() |  |  |

## `rida.aprobacion_cadena`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_cadena` | `bigint` | NO | nextval('rida.aprobacion_cadena_id_ca... | ✔ |  |
| 2 | `id_modalidad` | `integer` | sí |  |  | ✔ |
| 3 | `nivel` | `character varying(20)` | NO |  |  |  |
| 4 | `orden` | `smallint` | NO |  |  |  |
| 5 | `activo` | `boolean` | NO | true |  |  |

## `rida.aprobacion_cadena_ayuda`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_cadena` | `bigint` | NO | nextval('rida.aprobacion_cadena_ayuda... | ✔ |  |
| 2 | `id_modalidad` | `integer` | sí |  |  | ✔ |
| 3 | `nivel` | `character varying(20)` | NO |  |  |  |
| 4 | `orden` | `smallint` | NO |  |  |  |
| 5 | `activo` | `boolean` | NO | true |  |  |

## `rida.aprobaciones_ayuda_humanitaria`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_aprobacion` | `bigint` | NO | nextval('rida.aprobaciones_ayuda_huma... | ✔ |  |
| 2 | `id_solicitud` | `bigint` | NO |  |  | ✔ |
| 3 | `nivel` | `character varying(20)` | NO |  |  |  |
| 4 | `estado` | `character varying(20)` | NO | 'pendiente'::character varying |  |  |
| 5 | `observacion` | `text` | sí |  |  |  |
| 6 | `por` | `integer` | sí |  |  | ✔ |
| 7 | `fecha` | `timestamp without time zone` | sí | CURRENT_TIMESTAMP |  |  |

## `rida.aprobaciones_solicitud`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_aprobacion` | `bigint` | NO | nextval('rida.aprobaciones_solicitud_... | ✔ |  |
| 2 | `id_solicitud` | `bigint` | NO |  |  | ✔ |
| 3 | `nivel` | `character varying(20)` | NO |  |  |  |
| 4 | `estado` | `character varying(20)` | NO | 'pendiente'::character varying |  |  |
| 5 | `observacion` | `text` | sí |  |  |  |
| 6 | `por` | `integer` | sí |  |  | ✔ |
| 7 | `fecha` | `timestamp without time zone` | sí |  |  |  |

## `rida.bitacora`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_bitacora` | `bigint` | NO | nextval('rida.bitacora_id_bitacora_se... | ✔ |  |
| 2 | `id_solicitud` | `integer` | NO |  |  | ✔ |
| 3 | `paso_orden` | `integer` | sí |  |  |  |
| 4 | `paso_nombre` | `character varying(150)` | sí |  |  |  |
| 5 | `accion` | `character varying(20)` | sí |  |  |  |
| 6 | `estado_resultante` | `character varying(30)` | sí |  |  |  |
| 7 | `observaciones` | `text` | sí |  |  |  |
| 8 | `id_usuario` | `integer` | sí |  |  | ✔ |
| 9 | `fecha` | `timestamp without time zone` | sí | CURRENT_TIMESTAMP |  |  |

## `rida.cat_almacen`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_almacen` | `integer` | NO | nextval('rida.cat_almacen_id_almacen_... | ✔ |  |
| 2 | `codigo` | `character varying(20)` | NO |  |  |  |
| 3 | `nombre` | `character varying(100)` | NO |  |  |  |
| 4 | `nivel` | `character varying(20)` | sí | 'nacional'::character varying |  |  |
| 5 | `id_departamento` | `integer` | sí |  |  | ✔ |
| 6 | `responsable` | `character varying(150)` | sí |  |  |  |
| 7 | `activo` | `boolean` | sí | true |  |  |

## `rida.cat_articulo`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_articulo` | `integer` | NO | nextval('rida.cat_articulo_id_articul... | ✔ |  |
| 2 | `id_categoria_ayuda` | `integer` | NO |  |  | ✔ |
| 3 | `codigo` | `character varying(30)` | sí |  |  |  |
| 4 | `nombre` | `character varying(150)` | NO |  |  |  |
| 5 | `unidad_de_medida` | `character varying(20)` | sí | 'unidad'::character varying |  | ✔ |
| 6 | `peso_unitario_kg` | `numeric(10,3)` | sí |  |  |  |
| 7 | `costo_referencia_bs` | `numeric(12,2)` | sí |  |  |  |
| 8 | `activo` | `boolean` | sí | true |  |  |
| 9 | `controla_lote` | `boolean` | NO | false |  |  |
| 10 | `controla_vencimiento` | `boolean` | NO | false |  |  |
| 11 | `volumen_unitario_m3` | `numeric(10,4)` | sí |  |  |  |

## `rida.cat_categoria_ayuda`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_categoria_ayuda` | `integer` | NO | nextval('rida.cat_categoria_ayuda_id_... | ✔ |  |
| 2 | `codigo` | `character varying(30)` | NO |  |  |  |
| 3 | `nombre` | `character varying(100)` | NO |  |  |  |
| 4 | `descripcion` | `text` | sí |  |  |  |
| 5 | `activo` | `boolean` | sí | true |  |  |

## `rida.cat_condicion_hogar`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_condicion` | `integer` | NO | nextval('rida.cat_condicion_hogar_id_... | ✔ |  |
| 2 | `codigo` | `character varying(20)` | NO |  |  |  |
| 3 | `nombre` | `character varying(50)` | NO |  |  |  |
| 4 | `descripcion` | `text` | sí |  |  |  |

## `rida.cat_enfermedad_cronica`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_enfermedad` | `integer` | NO | nextval('rida.cat_enfermedad_cronica_... | ✔ |  |
| 2 | `codigo` | `character varying(20)` | NO |  |  |  |
| 3 | `nombre` | `character varying(80)` | NO |  |  |  |
| 4 | `requiere_medicacion_continua` | `boolean` | sí | true |  |  |
| 5 | `activo` | `boolean` | sí | true |  |  |

## `rida.cat_estado_evento`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_estado_evento` | `integer` | NO | nextval('rida.cat_estado_evento_id_es... | ✔ |  |
| 2 | `codigo` | `character varying(30)` | NO |  |  |  |
| 3 | `nombre` | `character varying(80)` | NO |  |  |  |
| 4 | `descripcion` | `text` | sí |  |  |  |
| 5 | `orden` | `integer` | sí |  |  |  |
| 6 | `activo` | `boolean` | sí | true |  |  |

## `rida.cat_estado_formulario`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_estado_formulario` | `integer` | NO | nextval('rida.cat_estado_formulario_i... | ✔ |  |
| 2 | `codigo` | `character varying(30)` | NO |  |  |  |
| 3 | `nombre` | `character varying(80)` | NO |  |  |  |
| 4 | `descripcion` | `text` | sí |  |  |  |
| 5 | `orden` | `integer` | sí |  |  |  |
| 6 | `activo` | `boolean` | sí | true |  |  |

## `rida.cat_estado_rida`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_estado_rida` | `integer` | NO | nextval('rida.cat_estado_rida_id_esta... | ✔ |  |
| 2 | `codigo` | `character varying(40)` | NO |  |  |  |
| 3 | `nombre` | `character varying(80)` | NO |  |  |  |
| 4 | `tono` | `character varying(20)` | NO | 'neutral'::character varying |  |  |
| 5 | `orden` | `integer` | NO | 0 |  |  |
| 6 | `activo` | `boolean` | NO | true |  |  |

## `rida.cat_etapa_solicitud`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_etapa` | `integer` | NO | nextval('rida.cat_etapa_solicitud_id_... | ✔ |  |
| 2 | `codigo` | `character varying(30)` | NO |  |  |  |
| 3 | `nombre` | `character varying(100)` | NO |  |  |  |
| 4 | `orden` | `integer` | NO |  |  |  |
| 5 | `activo` | `boolean` | NO | true |  |  |

## `rida.cat_insumo_rehabilitacion`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_insumo` | `integer` | NO | nextval('rida.cat_insumo_rehabilitaci... | ✔ |  |
| 2 | `id_tipo_rehabilitacion` | `integer` | NO |  |  | ✔ |
| 3 | `codigo` | `character varying(30)` | sí |  |  |  |
| 4 | `nombre` | `character varying(150)` | NO |  |  |  |
| 5 | `unidad_de_medida` | `character varying(20)` | sí | 'unidad'::character varying |  |  |
| 6 | `costo_referencia_bs` | `numeric(12,2)` | sí |  |  |  |
| 7 | `activo` | `boolean` | NO | true |  |  |

## `rida.cat_modalidad`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_modalidad` | `integer` | NO | nextval('rida.cat_modalidad_id_modali... | ✔ |  |
| 2 | `codigo` | `character varying(30)` | NO |  |  |  |
| 3 | `nombre` | `character varying(100)` | NO |  |  |  |
| 4 | `descripcion` | `text` | sí |  |  |  |
| 5 | `orden` | `integer` | sí |  |  |  |
| 6 | `activo` | `boolean` | sí | true |  |  |
| 7 | `tiene_motor_calculo` | `boolean` | NO | false |  |  |

## `rida.cat_parentesco`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_parentesco` | `integer` | NO | nextval('rida.cat_parentesco_id_paren... | ✔ |  |
| 2 | `codigo` | `character varying(20)` | NO |  |  |  |
| 3 | `nombre` | `character varying(50)` | NO |  |  |  |
| 4 | `activo` | `boolean` | sí | true |  |  |

## `rida.cat_requisito`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_requisito` | `integer` | NO | nextval('rida.cat_requisito_id_requis... | ✔ |  |
| 2 | `id_modalidad` | `integer` | NO |  |  | ✔ |
| 3 | `orden` | `integer` | NO |  |  |  |
| 4 | `nombre_paso` | `character varying(150)` | NO |  |  |  |
| 5 | `id_tipo_documento` | `integer` | sí |  |  | ✔ |
| 6 | `instancia` | `integer` | NO |  |  |  |
| 7 | `es_documento` | `boolean` | sí | true |  |  |
| 8 | `es_hito_aprobacion` | `boolean` | sí | false |  |  |
| 9 | `activo` | `boolean` | sí | true |  |  |

## `rida.cat_sector`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_sector` | `integer` | NO | nextval('rida.cat_sector_id_sector_se... | ✔ |  |
| 2 | `codigo` | `character varying(20)` | NO |  |  |  |
| 3 | `nombre` | `character varying(80)` | NO |  |  |  |
| 4 | `activo` | `boolean` | sí | true |  |  |

## `rida.cat_tipo_albergue`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_cat_tipo_albergue` | `integer` | NO | nextval('rida.cat_tipo_albergue_id_ca... | ✔ |  |
| 2 | `nombre` | `character varying(80)` | NO |  |  |  |

## `rida.cat_tipo_discapacidad`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_discapacidad` | `integer` | NO | nextval('rida.cat_tipo_discapacidad_i... | ✔ |  |
| 2 | `codigo` | `character varying(20)` | NO |  |  |  |
| 3 | `nombre` | `character varying(50)` | NO |  |  |  |
| 4 | `requiere_movilidad` | `boolean` | sí | false |  |  |
| 5 | `activo` | `boolean` | sí | true |  |  |

## `rida.cat_tipo_rehabilitacion`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_tipo_rehabilitacion` | `integer` | NO | nextval('rida.cat_tipo_rehabilitacion... | ✔ |  |
| 2 | `codigo` | `character varying(50)` | NO |  |  |  |
| 3 | `nombre` | `character varying(150)` | NO |  |  |  |
| 4 | `descripcion` | `text` | sí |  |  |  |
| 5 | `id_modalidad` | `integer` | sí |  |  | ✔ |
| 6 | `activo` | `boolean` | NO | true |  |  |

## `rida.cat_unidad_medida`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_unidad_medida` | `integer` | NO | nextval('rida.cat_unidad_medida_id_un... | ✔ |  |
| 2 | `codigo` | `character varying(20)` | NO |  |  |  |
| 3 | `nombre` | `character varying(50)` | NO |  |  |  |
| 4 | `activo` | `boolean` | NO | true |  |  |

## `rida.cat_unidad_militar`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_unidad` | `integer` | NO | nextval('rida.cat_unidad_militar_id_u... | ✔ |  |
| 2 | `codigo` | `character varying(20)` | NO |  |  |  |
| 3 | `nombre` | `character varying(150)` | NO |  |  |  |
| 4 | `comando` | `character varying(20)` | sí |  |  |  |
| 5 | `activo` | `boolean` | sí | true |  |  |

## `rida.comando_incidente`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_comando` | `integer` | NO | nextval('rida.comando_incidente_id_co... | ✔ |  |
| 2 | `id_solicitud` | `integer` | sí |  |  | ✔ |
| 3 | `codigo` | `character varying(20)` | sí |  |  |  |
| 4 | `fecha_conformacion` | `timestamp without time zone` | sí |  |  |  |
| 5 | `responsable` | `character varying(150)` | sí |  |  |  |
| 6 | `estado` | `character varying(20)` | sí | 'ACTIVO'::character varying |  |  |

## `rida.contratacion`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_contratacion` | `integer` | NO | nextval('rida.contratacion_id_contrat... | ✔ |  |
| 2 | `id_solicitud` | `integer` | NO |  |  | ✔ |
| 3 | `id_proforma` | `integer` | sí |  |  | ✔ |
| 4 | `id_proveedor` | `integer` | sí |  |  | ✔ |
| 5 | `responsable_recepcion` | `character varying(150)` | sí |  |  |  |
| 6 | `fecha_inicio` | `date` | sí |  |  |  |
| 7 | `fecha_fin` | `date` | sí |  |  |  |
| 8 | `codigo_siges` | `character varying(50)` | sí |  |  |  |
| 9 | `estado` | `character varying(20)` | sí | 'EN_EJECUCION'::character varying |  |  |

## `rida.detalle_parametro_kit`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_detalle_regla` | `integer` | NO | nextval('rida.detalle_parametro_kit_i... | ✔ |  |
| 2 | `id_regla` | `integer` | NO |  |  | ✔ |
| 3 | `id_articulo` | `integer` | NO |  |  | ✔ |
| 4 | `cantidad_base_diaria` | `numeric(8,3)` | NO | 0 |  |  |
| 5 | `cantidad_min` | `numeric(12,2)` | sí |  |  |  |
| 6 | `cantidad_max` | `numeric(12,2)` | sí |  |  |  |

## `rida.ejecucion_calculo`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_calculo` | `uuid` | NO | gen_random_uuid() | ✔ |  |
| 2 | `id_solicitud` | `integer` | NO |  |  | ✔ |
| 3 | `modo` | `character varying(20)` | NO | 'operativo'::character varying |  |  |
| 4 | `estado` | `character varying(20)` | NO | 'completado'::character varying |  |  |
| 5 | `fecha_ejecucion` | `timestamp without time zone` | NO | CURRENT_TIMESTAMP |  |  |
| 6 | `id_usuario` | `integer` | sí |  |  |  |

## `rida.ejecucion_calculo_detalle`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_detalle` | `bigint` | NO | nextval('rida.ejecucion_calculo_detal... | ✔ |  |
| 2 | `id_calculo` | `uuid` | NO |  |  | ✔ |
| 3 | `id_familia` | `integer` | NO |  |  | ✔ |
| 4 | `id_regla` | `integer` | NO |  |  | ✔ |
| 5 | `id_version` | `integer` | NO |  |  | ✔ |
| 6 | `id_articulo` | `integer` | NO |  |  | ✔ |
| 7 | `cantidad_calculada` | `numeric(12,2)` | NO |  |  |  |
| 8 | `unidad_medida` | `character varying(20)` | sí |  |  |  |

## `rida.entrega`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_entrega` | `integer` | NO | nextval('rida.entrega_id_entrega_seq'... | ✔ |  |
| 2 | `id_solicitud` | `integer` | NO |  |  | ✔ |
| 3 | `id_almacen` | `integer` | sí |  |  | ✔ |
| 4 | `tipo` | `character varying(30)` | sí |  |  |  |
| 5 | `id_unidad_militar` | `integer` | sí |  |  | ✔ |
| 6 | `responsable` | `character varying(150)` | sí |  |  |  |
| 7 | `transporte` | `character varying(100)` | sí |  |  |  |
| 8 | `placa` | `character varying(20)` | sí |  |  |  |
| 9 | `fecha_salida` | `timestamp without time zone` | sí |  |  |  |
| 10 | `fecha_entrega` | `timestamp without time zone` | sí |  |  |  |
| 11 | `estado` | `character varying(20)` | sí | 'AUTORIZADA'::character varying |  |  |
| 12 | `observaciones` | `text` | sí |  |  |  |
| 13 | `nro_orden` | `character varying(40)` | sí |  |  |  |
| 14 | `estado_despacho` | `character varying(30)` | sí | 'GENERADA'::character varying |  |  |
| 15 | `firmas` | `jsonb` | sí |  |  |  |
| 16 | `id_documento` | `integer` | sí |  |  | ✔ |
| 17 | `observaciones_acta` | `text` | sí |  |  |  |
| 18 | `id_solicitud_salida` | `integer` | sí |  |  |  |
| 19 | `fecha_despacho` | `timestamp without time zone` | sí |  |  |  |
| 20 | `id_usuario_despacha` | `integer` | sí |  |  |  |
| 21 | `id_documento_lista_firmada` | `bigint` | sí |  |  |  |
| 22 | `fecha_creacion` | `timestamp without time zone` | sí | now() |  |  |
| 23 | `fecha_modificacion` | `timestamp without time zone` | sí | now() |  |  |
| 24 | `id_usuario_crea` | `integer` | sí |  |  | ✔ |
| 25 | `id_usuario_modifica` | `integer` | sí |  |  | ✔ |
| 26 | `estado_nuevo` | `character varying(20)` | sí |  |  |  |

## `rida.entrega_beneficiario`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_entrega_beneficiario` | `integer` | NO | nextval('rida.entrega_beneficiario_id... | ✔ |  |
| 2 | `id_entrega` | `integer` | NO |  |  | ✔ |
| 3 | `id_familia` | `integer` | NO |  |  | ✔ |
| 4 | `id_articulo` | `integer` | sí |  |  | ✔ |
| 5 | `cantidad` | `numeric(12,2)` | NO |  |  |  |
| 6 | `fecha` | `date` | sí |  |  |  |
| 7 | `evidencia` | `character varying(500)` | sí |  |  |  |
| 8 | `firma_digital` | `boolean` | sí | false |  |  |
| 9 | `observaciones` | `text` | sí |  |  |  |
| 10 | `codigo_familia` | `character varying(30)` | sí |  |  |  |
| 11 | `ci_jefe_familia` | `character varying(20)` | sí |  |  |  |
| 12 | `nombre_jefe_familia` | `character varying(150)` | sí |  |  |  |
| 13 | `metodo_verificacion` | `character varying(30)` | sí |  |  |  |
| 14 | `id_usuario_entrega` | `integer` | sí |  |  |  |
| 15 | `fecha_hora_entrega` | `timestamp without time zone` | sí |  |  |  |
| 16 | `id_documento_lista_firmada` | `bigint` | sí |  |  |  |
| 17 | `fecha_creacion` | `timestamp without time zone` | sí | now() |  |  |
| 18 | `fecha_modificacion` | `timestamp without time zone` | sí | now() |  |  |
| 19 | `id_usuario_crea` | `integer` | sí |  |  | ✔ |
| 20 | `id_usuario_modifica` | `integer` | sí |  |  | ✔ |
| 21 | `id_acta_entrega` | `bigint` | sí |  |  |  |
| 22 | `testigo_nombre` | `character varying(150)` | sí |  |  |  |
| 23 | `testigo_ci` | `character varying(20)` | sí |  |  |  |
| 24 | `parentesco` | `character varying(50)` | sí |  |  |  |
| 25 | `tipo_documento` | `character varying(15)` | sí | 'CI'::character varying |  |  |
| 26 | `id_usuario_recibe_distinto` | `integer` | sí |  |  |  |

## `rida.entrega_detalle`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_detalle` | `integer` | NO | nextval('rida.entrega_detalle_id_deta... | ✔ |  |
| 2 | `id_entrega` | `integer` | NO |  |  | ✔ |
| 3 | `id_articulo` | `integer` | NO |  |  | ✔ |
| 4 | `cantidad` | `numeric(12,2)` | NO |  |  |  |
| 5 | `peso_kg` | `numeric(12,2)` | sí |  |  |  |
| 6 | `valor_bs` | `numeric(14,2)` | sí |  |  |  |
| 7 | `lote` | `character varying(40)` | sí |  |  |  |
| 8 | `fecha_vencimiento` | `date` | sí |  |  |  |
| 9 | `cantidad_despachada` | `numeric(12,2)` | sí |  |  |  |
| 10 | `cantidad_entregada_acumulada` | `numeric(12,2)` | sí | 0 |  |  |
| 11 | `fecha_creacion` | `timestamp without time zone` | sí | now() |  |  |

## `rida.evento_rida`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_evento_rida` | `integer` | NO | nextval('rida.evento_rida_id_evento_r... | ✔ |  |
| 2 | `id_edan` | `bigint` | NO |  |  | ✔ |
| 3 | `id_estado` | `integer` | NO | 1 |  | ✔ |
| 4 | `id_usuario_habilito` | `integer` | sí |  |  | ✔ |
| 5 | `fecha_habilitacion` | `timestamp without time zone` | sí | (now() AT TIME ZONE 'America/La_Paz':... |  |  |
| 6 | `id_usuario_cierro` | `integer` | sí |  |  | ✔ |
| 7 | `fecha_cierre` | `timestamp without time zone` | sí |  |  |  |
| 8 | `fecha_creacion` | `timestamp without time zone` | sí | (now() AT TIME ZONE 'America/La_Paz':... |  |  |
| 9 | `fecha_modificacion` | `timestamp without time zone` | sí | (now() AT TIME ZONE 'America/La_Paz':... |  |  |
| 10 | `codigo` | `character varying(35)` | NO |  |  |  |

## `rida.familia`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_familia` | `integer` | NO | nextval('rida.familia_id_familia_seq'... | ✔ |  |
| 2 | `id_formulario` | `integer` | NO |  |  | ✔ |
| 3 | `id_familia_off` | `character varying(36)` | sí |  |  |  |
| 4 | `id_edan_localidad` | `integer` | sí |  |  | ✔ |
| 5 | `id_ubicacion_familia` | `integer` | sí |  |  | ✔ |
| 6 | `fecha_creacion` | `timestamp without time zone` | sí | CURRENT_TIMESTAMP |  |  |
| 7 | `fecha_modificacion` | `timestamp without time zone` | sí | CURRENT_TIMESTAMP |  |  |
| 8 | `id_necesidad` | `integer` | sí |  |  | ✔ |
| 9 | `observacion` | `text` | sí |  |  |  |

## `rida.formulario_rida`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_formulario` | `integer` | NO | nextval('rida.formulario_rida_id_form... | ✔ |  |
| 2 | `id_edan_localidad` | `integer` | sí |  |  | ✔ |
| 3 | `id_edan` | `bigint` | sí |  |  | ✔ |
| 4 | `id_usuario` | `integer` | sí |  |  | ✔ |
| 5 | `fecha_creacion` | `timestamp without time zone` | sí | CURRENT_TIMESTAMP |  |  |
| 6 | `fecha_modificacion` | `timestamp without time zone` | sí | CURRENT_TIMESTAMP |  |  |
| 7 | `id_estado` | `integer` | NO | 1 |  | ✔ |
| 8 | `id_evento_rida` | `integer` | sí |  |  | ✔ |

## `rida.integrante`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_integrante` | `integer` | NO | nextval('rida.integrante_id_integrant... | ✔ |  |
| 2 | `id_familia` | `integer` | NO |  |  | ✔ |
| 3 | `sexo` | `character(1)` | sí |  |  |  |
| 4 | `fecha_nacimiento` | `date` | sí |  |  |  |
| 5 | `numero_ci` | `character varying(15)` | sí |  |  |  |
| 6 | `id_parentesco` | `integer` | sí |  |  | ✔ |
| 7 | `es_jefe` | `boolean` | sí | false |  |  |
| 8 | `gestante_semanas` | `integer` | sí |  |  |  |
| 9 | `lactante_meses` | `integer` | sí |  |  |  |
| 10 | `id_discapacidad` | `integer` | sí |  |  | ✔ |
| 11 | `id_enfermedad` | `integer` | sí |  |  | ✔ |
| 12 | `telefono` | `character varying(20)` | sí |  |  |  |
| 13 | `nombre` | `character varying(100)` | NO | ''::character varying |  |  |
| 14 | `apellido` | `character varying(100)` | NO | ''::character varying |  |  |
| 15 | `id_integrante_off` | `character varying(36)` | sí |  |  |  |
| 16 | `fecha_creacion` | `timestamp without time zone` | sí | CURRENT_TIMESTAMP |  |  |
| 17 | `fecha_modificacion` | `timestamp without time zone` | sí | CURRENT_TIMESTAMP |  |  |
| 18 | `numero_documento` | `character varying(20)` | sí |  |  |  |
| 19 | `tipo_documento` | `character varying(20)` | sí | 'CARNET'::character varying |  |  |

## `rida.necesidad`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_necesidad` | `integer` | NO | nextval('rida.necesidad_id_necesidad_... | ✔ |  |
| 2 | `id_familia` | `integer` | sí |  |  | ✔ |
| 3 | `id_categoria_ayuda` | `integer` | NO |  |  | ✔ |
| 4 | `id_articulo` | `integer` | sí |  |  | ✔ |
| 5 | `cantidad` | `numeric(12,2)` | sí |  |  |  |
| 6 | `unidad_de_medida` | `character varying(20)` | sí |  |  |  |
| 7 | `prioridad` | `smallint` | sí | 3 |  |  |
| 8 | `justificacion` | `text` | sí |  |  |  |
| 9 | `fecha_requerida` | `date` | sí |  |  |  |
| 10 | `id_necesidad_off` | `character varying(50)` | sí |  |  |  |
| 11 | `fecha_creacion` | `timestamp without time zone` | sí | CURRENT_TIMESTAMP |  |  |
| 12 | `fecha_modificacion` | `timestamp without time zone` | sí | CURRENT_TIMESTAMP |  |  |
| 13 | `estado` | `boolean` | sí | false |  |  |
| 14 | `fuente` | `character varying(20)` | NO | 'manual'::character varying |  |  |
| 15 | `id_regla_necesidad` | `integer` | sí |  |  | ✔ |

## `rida.proforma`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_proforma` | `integer` | NO | nextval('rida.proforma_id_proforma_se... | ✔ |  |
| 2 | `id_solicitud` | `integer` | NO |  |  | ✔ |
| 3 | `id_proveedor` | `integer` | NO |  |  | ✔ |
| 4 | `monto_bs` | `numeric(14,2)` | sí |  |  |  |
| 5 | `horas_maquinaria` | `numeric(10,2)` | sí |  |  |  |
| 6 | `descripcion_servicio` | `text` | sí |  |  |  |
| 7 | `seleccionada` | `boolean` | sí | false |  |  |
| 8 | `fecha_presentacion` | `date` | sí |  |  |  |

## `rida.proveedor`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_proveedor` | `integer` | NO | nextval('rida.proveedor_id_proveedor_... | ✔ |  |
| 2 | `nombre` | `character varying(200)` | NO |  |  |  |
| 3 | `nit` | `character varying(30)` | sí |  |  |  |
| 4 | `rubro` | `character varying(100)` | sí |  |  |  |
| 5 | `representante` | `character varying(150)` | sí |  |  |  |
| 6 | `telefono` | `character varying(20)` | sí |  |  |  |
| 7 | `activo` | `boolean` | sí | true |  |  |

## `rida.proyecto`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_proyecto` | `integer` | NO | nextval('rida.proyecto_id_proyecto_se... | ✔ |  |
| 2 | `id_solicitud` | `integer` | NO |  |  | ✔ |
| 3 | `id_sector` | `integer` | sí |  |  | ✔ |
| 4 | `tipo` | `character varying(30)` | sí |  |  |  |
| 5 | `nombre` | `character varying(200)` | NO |  |  |  |
| 6 | `descripcion` | `text` | sí |  |  |  |
| 7 | `geom` | `geometry(Geometry,4326)` | sí |  |  |  |
| 8 | `monto_estimado` | `numeric(14,2)` | sí |  |  |  |
| 9 | `moneda` | `character(3)` | sí | 'BOB'::bpchar |  |  |
| 10 | `fuente_financiamiento` | `character varying(100)` | sí |  |  |  |
| 11 | `incorpora_gestion_riesgo` | `boolean` | sí | true |  |  |
| 12 | `criterios_prospectiva` | `text` | sí |  |  |  |
| 13 | `criterios_correctiva` | `text` | sí |  |  |  |
| 14 | `estado` | `character varying(20)` | sí | 'EN_EVALUACION'::character varying |  |  |
| 15 | `fecha_inicio` | `date` | sí |  |  |  |
| 16 | `fecha_fin` | `date` | sí |  |  |  |

## `rida.regla_calculo_kit`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_regla` | `integer` | NO | nextval('rida.regla_calculo_kit_id_re... | ✔ |  |
| 2 | `nombre_regla` | `character varying(100)` | NO |  |  |  |
| 3 | `criterio_aplicacion` | `character varying(30)` | NO |  |  |  |
| 4 | `rango_edad_min_dias` | `integer` | sí |  |  |  |
| 5 | `rango_edad_max_dias` | `integer` | sí |  |  |  |
| 6 | `requiere_gestante` | `boolean` | NO | false |  |  |
| 7 | `requiere_discapacidad` | `boolean` | NO | false |  |  |
| 8 | `sexo` | `character(1)` | sí |  |  |  |
| 9 | `dias_duracion` | `integer` | sí |  |  |  |
| 10 | `redondeo` | `character varying(10)` | NO | 'piso'::character varying |  |  |
| 11 | `prioridad` | `integer` | NO | 100 |  |  |
| 12 | `activo` | `boolean` | NO | true |  |  |
| 13 | `orden` | `integer` | NO | 0 |  |  |
| 14 | `fecha_creacion` | `timestamp without time zone` | NO | CURRENT_TIMESTAMP |  |  |
| 15 | `fecha_modificacion` | `timestamp without time zone` | NO | CURRENT_TIMESTAMP |  |  |
| 16 | `estado` | `character varying(20)` | NO | 'borrador'::character varying |  |  |

## `rida.regla_calculo_version`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_version` | `bigint` | NO | nextval('rida.regla_calculo_version_i... | ✔ |  |
| 2 | `id_regla` | `integer` | NO |  |  | ✔ |
| 3 | `numero_version` | `integer` | NO |  |  |  |
| 4 | `configuracion_json` | `jsonb` | NO |  |  |  |
| 5 | `fecha_publicacion` | `timestamp without time zone` | NO | CURRENT_TIMESTAMP |  |  |
| 6 | `publicado_por` | `integer` | sí |  |  |  |

## `rida.regla_necesidad`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_regla_necesidad` | `integer` | NO | nextval('rida.regla_necesidad_id_regl... | ✔ |  |
| 2 | `nombre` | `character varying(100)` | NO |  |  |  |
| 3 | `criterio_aplicacion` | `character varying(30)` | NO |  |  |  |
| 4 | `id_categoria_ayuda` | `integer` | NO |  |  | ✔ |
| 5 | `id_articulo` | `integer` | NO |  |  | ✔ |
| 6 | `cantidad_base` | `numeric(8,3)` | NO | 0 |  |  |
| 7 | `dias_duracion` | `integer` | sí |  |  |  |
| 8 | `condiciones` | `jsonb` | NO | '{}'::jsonb |  |  |
| 9 | `prioridad` | `integer` | NO | 100 |  |  |
| 10 | `orden` | `integer` | NO | 0 |  |  |
| 11 | `activo` | `boolean` | NO | true |  |  |
| 12 | `fecha_creacion` | `timestamp without time zone` | NO | CURRENT_TIMESTAMP |  |  |
| 13 | `fecha_modificacion` | `timestamp without time zone` | NO | CURRENT_TIMESTAMP |  |  |

## `rida.requerimiento_umee`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_requerimiento` | `integer` | NO | nextval('rida.requerimiento_umee_id_r... | ✔ |  |
| 2 | `id_comando` | `integer` | sí |  |  | ✔ |
| 3 | `id_solicitud` | `integer` | NO |  |  | ✔ |
| 4 | `informe_necesidades` | `text` | sí |  |  |  |
| 5 | `prioridad` | `smallint` | sí | 3 |  |  |
| 6 | `fecha` | `date` | sí |  |  |  |
| 7 | `estado` | `character varying(20)` | sí | 'PENDIENTE'::character varying |  |  |

## `rida.solicitud`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_solicitud` | `integer` | NO | nextval('rida.solicitud_id_solicitud_... | ✔ |  |
| 2 | `id_modalidad` | `integer` | NO |  |  | ✔ |
| 3 | `etapa` | `character varying(30)` | NO | 'BORRADOR'::character varying |  |  |
| 4 | `id_municipio` | `integer` | sí |  |  | ✔ |
| 5 | `id_departamento` | `integer` | sí |  |  | ✔ |
| 6 | `fecha_inicio` | `timestamp without time zone` | sí | CURRENT_TIMESTAMP |  |  |
| 7 | `observaciones` | `text` | sí |  |  |  |
| 8 | `fecha_cierre` | `timestamp without time zone` | sí |  |  |  |
| 9 | `id_usuario_crea` | `integer` | sí |  |  | ✔ |
| 10 | `id_evento_rida` | `integer` | NO |  |  | ✔ |

## `rida.solicitud_articulo`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_solicitud_articulo` | `integer` | NO | nextval('rida.solicitud_articulo_id_s... | ✔ |  |
| 2 | `id_solicitud` | `integer` | NO |  |  | ✔ |
| 3 | `id_articulo` | `integer` | NO |  |  | ✔ |
| 4 | `id_regla` | `integer` | sí |  |  | ✔ |
| 5 | `cantidad` | `numeric(12,2)` | NO | 0 |  |  |
| 6 | `unidad` | `character varying(30)` | sí |  |  |  |
| 7 | `aprobado` | `boolean` | NO | false |  |  |
| 8 | `fuente` | `character varying(20)` | NO | 'motor'::character varying |  |  |
| 9 | `observaciones` | `character varying(500)` | sí |  |  |  |
| 10 | `fecha` | `timestamp without time zone` | NO | CURRENT_TIMESTAMP |  |  |
| 11 | `cantidad_atendida_acumulada` | `numeric(12,2)` | sí | 0 |  |  |

## `rida.solicitud_documento`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_solicitud_documento` | `integer` | NO | nextval('rida.solicitud_documento_id_... | ✔ |  |
| 2 | `id_solicitud` | `integer` | NO |  |  | ✔ |
| 3 | `id_requisito` | `integer` | sí |  |  | ✔ |
| 4 | `id_documento` | `bigint` | NO |  |  | ✔ |
| 5 | `id_tipo_documento` | `integer` | sí |  |  | ✔ |
| 6 | `id_usuario_subio` | `integer` | sí |  |  | ✔ |
| 7 | `fecha_subida` | `timestamp without time zone` | sí | CURRENT_TIMESTAMP |  |  |
| 8 | `valido` | `boolean` | sí | true |  |  |
| 9 | `observaciones` | `text` | sí |  |  |  |

## `rida.solicitud_evaluacion`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_solicitud_evaluacion` | `integer` | NO | nextval('rida.solicitud_evaluacion_id... | ✔ |  |
| 2 | `id_solicitud` | `integer` | NO |  |  | ✔ |
| 3 | `id_usuario_tecnico` | `integer` | sí |  |  | ✔ |
| 4 | `observaciones` | `text` | sí |  |  |  |
| 5 | `fecha` | `timestamp without time zone` | NO | CURRENT_TIMESTAMP |  |  |

## `rida.ubicacion_familia`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_ubicacion_familia` | `integer` | NO | nextval('rida.ubicacion_familia_id_ub... | ✔ |  |
| 2 | `id_ubicacion_off` | `character varying(36)` | sí |  |  |  |
| 3 | `coordenada_lat` | `numeric(10,8)` | sí |  |  |  |
| 4 | `coordenada_lon` | `numeric(11,8)` | sí |  |  |  |
| 5 | `id_familia` | `integer` | NO |  |  | ✔ |
| 6 | `id_cat_tipo_albergue` | `integer` | sí |  |  | ✔ |
| 7 | `fecha_creacion` | `timestamp without time zone` | sí | CURRENT_TIMESTAMP |  |  |
| 8 | `fecha_modificacion` | `timestamp without time zone` | sí | CURRENT_TIMESTAMP |  |  |

