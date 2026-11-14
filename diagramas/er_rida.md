# Esquema `rida`

58 tablas.

```mermaid
erDiagram
  rida__almacen {
    integer id_almacen PK
    integer id_municipio FK
    integer id_departamento FK
    integer id_responsable_operativo FK
    integer creado_por FK
  }
  rida__almacen_entrada {
    bigint id_entrada PK
    integer id_almacen FK
    integer id_usuario_registra FK
    integer id_usuario_verifica FK
    integer anulado_por FK
    integer id_usuario_modifica FK
  }
  rida__almacen_entrada_detalle {
    bigint id_detalle_entrada PK
    bigint id_entrada FK
    integer id_articulo FK
  }
  rida__almacen_entrega_beneficiario_detalle {
    bigint id_detalle_eb PK
    bigint id_entrega_beneficiario FK
    integer id_articulo FK
  }
  rida__almacen_entrega_evidencia_offline {
    bigint id_evidencia_offline PK
  }
  rida__almacen_movimiento {
    bigint id_movimiento PK
    integer id_almacen FK
    integer id_articulo FK
    integer id_usuario FK
  }
  rida__almacen_solicitud {
    integer id_solicitud_salida PK
    integer id_solicitud FK
    integer id_almacen FK
    integer id_municipio FK
    integer id_departamento FK
    integer id_usuario_solicita FK
    integer id_usuario_autoriza FK
    integer id_usuario_modifica FK
  }
  rida__almacen_solicitud_detalle {
    integer id_detalle_sol_salida PK
    integer id_solicitud_salida FK
    integer id_articulo FK
  }
  rida__almacen_stock {
    bigint id_stock PK
    integer id_almacen FK
    integer id_articulo FK
  }
  rida__aprobacion_cadena {
    bigint id_cadena PK
    integer id_modalidad FK
  }
  rida__aprobacion_cadena_ayuda {
    bigint id_cadena PK
    integer id_modalidad FK
  }
  rida__aprobaciones_ayuda_humanitaria {
    bigint id_aprobacion PK
    bigint id_solicitud FK
    integer por FK
  }
  rida__aprobaciones_solicitud {
    bigint id_aprobacion PK
    bigint id_solicitud FK
    integer por FK
  }
  rida__bitacora {
    bigint id_bitacora PK
    integer id_solicitud FK
    integer id_usuario FK
  }
  rida__cat_almacen {
    integer id_almacen PK
    integer id_departamento FK
  }
  rida__cat_articulo {
    integer id_articulo PK
    integer id_categoria_ayuda FK
    character varying unidad_de_medida FK
  }
  rida__cat_categoria_ayuda {
    integer id_categoria_ayuda PK
  }
  rida__cat_condicion_hogar {
    integer id_condicion PK
  }
  rida__cat_enfermedad_cronica {
    integer id_enfermedad PK
  }
  rida__cat_estado_evento {
    integer id_estado_evento PK
  }
  rida__cat_estado_formulario {
    integer id_estado_formulario PK
  }
  rida__cat_estado_rida {
    integer id_estado_rida PK
  }
  rida__cat_etapa_solicitud {
    integer id_etapa PK
  }
  rida__cat_insumo_rehabilitacion {
    integer id_insumo PK
    integer id_tipo_rehabilitacion FK
  }
  rida__cat_modalidad {
    integer id_modalidad PK
  }
  rida__cat_parentesco {
    integer id_parentesco PK
  }
  rida__cat_requisito {
    integer id_requisito PK
    integer id_modalidad FK
    integer id_tipo_documento FK
  }
  rida__cat_sector {
    integer id_sector PK
  }
  rida__cat_tipo_albergue {
    integer id_cat_tipo_albergue PK
  }
  rida__cat_tipo_discapacidad {
    integer id_discapacidad PK
  }
  rida__cat_tipo_rehabilitacion {
    integer id_tipo_rehabilitacion PK
    integer id_modalidad FK
  }
  rida__cat_unidad_medida {
    integer id_unidad_medida PK
  }
  rida__cat_unidad_militar {
    integer id_unidad PK
  }
  rida__comando_incidente {
    integer id_comando PK
    integer id_solicitud FK
  }
  rida__contratacion {
    integer id_contratacion PK
    integer id_solicitud FK
    integer id_proforma FK
    integer id_proveedor FK
  }
  rida__detalle_parametro_kit {
    integer id_detalle_regla PK
    integer id_regla FK
    integer id_articulo FK
  }
  rida__ejecucion_calculo {
    uuid id_calculo PK
    integer id_solicitud FK
  }
  rida__ejecucion_calculo_detalle {
    bigint id_detalle PK
    uuid id_calculo FK
    integer id_familia FK
    integer id_regla FK
    integer id_version FK
    integer id_articulo FK
  }
  rida__entrega {
    integer id_entrega PK
    integer id_solicitud FK
    integer id_almacen FK
    integer id_unidad_militar FK
    integer id_documento FK
    integer id_usuario_crea FK
    integer id_usuario_modifica FK
  }
  rida__entrega_beneficiario {
    integer id_entrega_beneficiario PK
    integer id_entrega FK
    integer id_familia FK
    integer id_articulo FK
    integer id_usuario_crea FK
    integer id_usuario_modifica FK
  }
  rida__entrega_detalle {
    integer id_detalle PK
    integer id_entrega FK
    integer id_articulo FK
  }
  rida__evento_rida {
    integer id_evento_rida PK
    bigint id_edan FK
    integer id_estado FK
    integer id_usuario_habilito FK
    integer id_usuario_cierro FK
  }
  rida__familia {
    integer id_familia PK
    integer id_formulario FK
    integer id_edan_localidad FK
    integer id_ubicacion_familia FK
    integer id_necesidad FK
  }
  rida__formulario_rida {
    integer id_formulario PK
    integer id_edan_localidad FK
    bigint id_edan FK
    integer id_usuario FK
    integer id_estado FK
    integer id_evento_rida FK
  }
  rida__integrante {
    integer id_integrante PK
    integer id_familia FK
    integer id_parentesco FK
    integer id_discapacidad FK
    integer id_enfermedad FK
  }
  rida__necesidad {
    integer id_necesidad PK
    integer id_familia FK
    integer id_categoria_ayuda FK
    integer id_articulo FK
    integer id_regla_necesidad FK
  }
  rida__proforma {
    integer id_proforma PK
    integer id_solicitud FK
    integer id_proveedor FK
  }
  rida__proveedor {
    integer id_proveedor PK
  }
  rida__proyecto {
    integer id_proyecto PK
    integer id_solicitud FK
    integer id_sector FK
  }
  rida__regla_calculo_kit {
    integer id_regla PK
  }
  rida__regla_calculo_version {
    bigint id_version PK
    integer id_regla FK
  }
  rida__regla_necesidad {
    integer id_regla_necesidad PK
    integer id_categoria_ayuda FK
    integer id_articulo FK
  }
  rida__requerimiento_umee {
    integer id_requerimiento PK
    integer id_comando FK
    integer id_solicitud FK
  }
  rida__solicitud {
    integer id_solicitud PK
    integer id_modalidad FK
    integer id_municipio FK
    integer id_departamento FK
    integer id_usuario_crea FK
    integer id_evento_rida FK
  }
  rida__solicitud_articulo {
    integer id_solicitud_articulo PK
    integer id_solicitud FK
    integer id_articulo FK
    integer id_regla FK
  }
  rida__solicitud_documento {
    integer id_solicitud_documento PK
    integer id_solicitud FK
    integer id_requisito FK
    bigint id_documento FK
    integer id_tipo_documento FK
    integer id_usuario_subio FK
  }
  rida__solicitud_evaluacion {
    integer id_solicitud_evaluacion PK
    integer id_solicitud FK
    integer id_usuario_tecnico FK
  }
  rida__ubicacion_familia {
    integer id_ubicacion_familia PK
    integer id_familia FK
    integer id_cat_tipo_albergue FK
  }
  edan__edan {
    bigint id_edan PK
  }
  edan__edan_localidades {
    integer id_edan_localidad PK
  }
  repositorio__documentos {
    bigint id_documento PK
  }
  repositorio__tipo_documento {
    integer id_tipo_documento PK
  }
  shared__departamento {
    integer id PK
  }
  shared__municipio {
    integer id PK
  }
  usuarios__usuario {
    integer id_usuario PK
  }
  rida__almacen }o--|| shared__departamento : "id_departamento"
  rida__almacen }o--|| shared__municipio : "id_municipio"
  rida__almacen }o--|| usuarios__usuario : "id_responsable_operativo"
  rida__almacen }o--|| usuarios__usuario : "creado_por"
  rida__almacen_entrada }o--|| rida__almacen : "id_almacen"
  rida__almacen_entrada }o--|| usuarios__usuario : "id_usuario_registra"
  rida__almacen_entrada }o--|| usuarios__usuario : "anulado_por"
  rida__almacen_entrada }o--|| usuarios__usuario : "id_usuario_modifica"
  rida__almacen_entrada }o--|| usuarios__usuario : "id_usuario_verifica"
  rida__almacen_entrada_detalle }o--|| rida__almacen_entrada : "id_entrada"
  rida__almacen_entrada_detalle }o--|| rida__cat_articulo : "id_articulo"
  rida__almacen_entrega_beneficiario_detalle }o--|| rida__cat_articulo : "id_articulo"
  rida__almacen_entrega_beneficiario_detalle }o--|| rida__entrega_beneficiario : "id_entrega_beneficiario"
  rida__almacen_movimiento }o--|| rida__almacen : "id_almacen"
  rida__almacen_movimiento }o--|| rida__cat_articulo : "id_articulo"
  rida__almacen_movimiento }o--|| usuarios__usuario : "id_usuario"
  rida__almacen_solicitud }o--|| rida__almacen : "id_almacen"
  rida__almacen_solicitud }o--|| rida__solicitud : "id_solicitud"
  rida__almacen_solicitud }o--|| shared__departamento : "id_departamento"
  rida__almacen_solicitud }o--|| shared__municipio : "id_municipio"
  rida__almacen_solicitud }o--|| usuarios__usuario : "id_usuario_autoriza"
  rida__almacen_solicitud }o--|| usuarios__usuario : "id_usuario_solicita"
  rida__almacen_solicitud }o--|| usuarios__usuario : "id_usuario_modifica"
  rida__almacen_solicitud_detalle }o--|| rida__almacen_solicitud : "id_solicitud_salida"
  rida__almacen_solicitud_detalle }o--|| rida__cat_articulo : "id_articulo"
  rida__almacen_stock }o--|| rida__almacen : "id_almacen"
  rida__almacen_stock }o--|| rida__cat_articulo : "id_articulo"
  rida__aprobacion_cadena }o--|| rida__cat_modalidad : "id_modalidad"
  rida__aprobacion_cadena_ayuda }o--|| rida__cat_modalidad : "id_modalidad"
  rida__aprobaciones_ayuda_humanitaria }o--|| rida__solicitud : "id_solicitud"
  rida__aprobaciones_ayuda_humanitaria }o--|| usuarios__usuario : "por"
  rida__aprobaciones_solicitud }o--|| rida__solicitud : "id_solicitud"
  rida__aprobaciones_solicitud }o--|| usuarios__usuario : "por"
  rida__bitacora }o--|| rida__solicitud : "id_solicitud"
  rida__bitacora }o--|| usuarios__usuario : "id_usuario"
  rida__cat_almacen }o--|| shared__departamento : "id_departamento"
  rida__cat_articulo }o--|| rida__cat_categoria_ayuda : "id_categoria_ayuda"
  rida__cat_articulo }o--|| rida__cat_unidad_medida : "unidad_de_medida"
  rida__cat_insumo_rehabilitacion }o--|| rida__cat_tipo_rehabilitacion : "id_tipo_rehabilitacion"
  rida__cat_requisito }o--|| repositorio__tipo_documento : "id_tipo_documento"
  rida__cat_requisito }o--|| rida__cat_modalidad : "id_modalidad"
  rida__cat_tipo_rehabilitacion }o--|| rida__cat_modalidad : "id_modalidad"
  rida__comando_incidente }o--|| rida__solicitud : "id_solicitud"
  rida__contratacion }o--|| rida__proforma : "id_proforma"
  rida__contratacion }o--|| rida__proveedor : "id_proveedor"
  rida__contratacion }o--|| rida__solicitud : "id_solicitud"
  rida__detalle_parametro_kit }o--|| rida__cat_articulo : "id_articulo"
  rida__detalle_parametro_kit }o--|| rida__regla_calculo_kit : "id_regla"
  rida__ejecucion_calculo }o--|| rida__solicitud : "id_solicitud"
  rida__ejecucion_calculo_detalle }o--|| rida__cat_articulo : "id_articulo"
  rida__ejecucion_calculo_detalle }o--|| rida__ejecucion_calculo : "id_calculo"
  rida__ejecucion_calculo_detalle }o--|| rida__familia : "id_familia"
  rida__ejecucion_calculo_detalle }o--|| rida__regla_calculo_kit : "id_regla"
  rida__ejecucion_calculo_detalle }o--|| rida__regla_calculo_version : "id_version"
  rida__entrega }o--|| repositorio__documentos : "id_documento"
  rida__entrega }o--|| rida__cat_almacen : "id_almacen"
  rida__entrega }o--|| rida__cat_unidad_militar : "id_unidad_militar"
  rida__entrega }o--|| rida__solicitud : "id_solicitud"
  rida__entrega }o--|| usuarios__usuario : "id_usuario_modifica"
  rida__entrega }o--|| usuarios__usuario : "id_usuario_crea"
  rida__entrega_beneficiario }o--|| rida__cat_articulo : "id_articulo"
  rida__entrega_beneficiario }o--|| rida__entrega : "id_entrega"
  rida__entrega_beneficiario }o--|| rida__familia : "id_familia"
  rida__entrega_beneficiario }o--|| usuarios__usuario : "id_usuario_crea"
  rida__entrega_beneficiario }o--|| usuarios__usuario : "id_usuario_modifica"
  rida__entrega_detalle }o--|| rida__cat_articulo : "id_articulo"
  rida__entrega_detalle }o--|| rida__entrega : "id_entrega"
  rida__evento_rida }o--|| edan__edan : "id_edan"
  rida__evento_rida }o--|| rida__cat_estado_evento : "id_estado"
  rida__evento_rida }o--|| usuarios__usuario : "id_usuario_cierro"
  rida__evento_rida }o--|| usuarios__usuario : "id_usuario_habilito"
  rida__familia }o--|| edan__edan_localidades : "id_edan_localidad"
  rida__familia }o--|| rida__formulario_rida : "id_formulario"
  rida__familia }o--|| rida__necesidad : "id_necesidad"
  rida__familia }o--|| rida__ubicacion_familia : "id_ubicacion_familia"
  rida__formulario_rida }o--|| edan__edan : "id_edan"
  rida__formulario_rida }o--|| edan__edan_localidades : "id_edan_localidad"
  rida__formulario_rida }o--|| rida__cat_estado_formulario : "id_estado"
  rida__formulario_rida }o--|| rida__evento_rida : "id_evento_rida"
  rida__formulario_rida }o--|| usuarios__usuario : "id_usuario"
  rida__integrante }o--|| rida__cat_enfermedad_cronica : "id_enfermedad"
  rida__integrante }o--|| rida__cat_parentesco : "id_parentesco"
  rida__integrante }o--|| rida__cat_tipo_discapacidad : "id_discapacidad"
  rida__integrante }o--|| rida__familia : "id_familia"
  rida__necesidad }o--|| rida__cat_articulo : "id_articulo"
  rida__necesidad }o--|| rida__cat_categoria_ayuda : "id_categoria_ayuda"
  rida__necesidad }o--|| rida__familia : "id_familia"
  rida__necesidad }o--|| rida__regla_necesidad : "id_regla_necesidad"
  rida__proforma }o--|| rida__proveedor : "id_proveedor"
  rida__proforma }o--|| rida__solicitud : "id_solicitud"
  rida__proyecto }o--|| rida__cat_sector : "id_sector"
  rida__proyecto }o--|| rida__solicitud : "id_solicitud"
  rida__regla_calculo_version }o--|| rida__regla_calculo_kit : "id_regla"
  rida__regla_necesidad }o--|| rida__cat_articulo : "id_articulo"
  rida__regla_necesidad }o--|| rida__cat_categoria_ayuda : "id_categoria_ayuda"
  rida__requerimiento_umee }o--|| rida__comando_incidente : "id_comando"
  rida__requerimiento_umee }o--|| rida__solicitud : "id_solicitud"
  rida__solicitud }o--|| rida__cat_modalidad : "id_modalidad"
  rida__solicitud }o--|| rida__evento_rida : "id_evento_rida"
  rida__solicitud }o--|| shared__departamento : "id_departamento"
  rida__solicitud }o--|| shared__municipio : "id_municipio"
  rida__solicitud }o--|| usuarios__usuario : "id_usuario_crea"
  rida__solicitud_articulo }o--|| rida__cat_articulo : "id_articulo"
  rida__solicitud_articulo }o--|| rida__regla_calculo_kit : "id_regla"
  rida__solicitud_articulo }o--|| rida__solicitud : "id_solicitud"
  rida__solicitud_documento }o--|| repositorio__documentos : "id_documento"
  rida__solicitud_documento }o--|| repositorio__tipo_documento : "id_tipo_documento"
  rida__solicitud_documento }o--|| rida__cat_requisito : "id_requisito"
  rida__solicitud_documento }o--|| rida__solicitud : "id_solicitud"
  rida__solicitud_documento }o--|| usuarios__usuario : "id_usuario_subio"
  rida__solicitud_evaluacion }o--|| rida__solicitud : "id_solicitud"
  rida__solicitud_evaluacion }o--|| usuarios__usuario : "id_usuario_tecnico"
  rida__ubicacion_familia }o--|| rida__cat_tipo_albergue : "id_cat_tipo_albergue"
  rida__ubicacion_familia }o--|| rida__familia : "id_familia"
```

## Tablas

| Tabla | Columnas | PK | FK |
|---|---|---|---|
| `almacen` | 16 | id_almacen | 4 |
| `almacen_entrada` | 20 | id_entrada | 5 |
| `almacen_entrada_detalle` | 9 | id_detalle_entrada | 2 |
| `almacen_entrega_beneficiario_detalle` | 7 | id_detalle_eb | 2 |
| `almacen_entrega_evidencia_offline` | 18 | id_evidencia_offline | 0 |
| `almacen_movimiento` | 15 | id_movimiento | 3 |
| `almacen_solicitud` | 17 | id_solicitud_salida | 7 |
| `almacen_solicitud_detalle` | 6 | id_detalle_sol_salida | 2 |
| `almacen_stock` | 13 | id_stock | 2 |
| `aprobacion_cadena` | 5 | id_cadena | 1 |
| `aprobacion_cadena_ayuda` | 5 | id_cadena | 1 |
| `aprobaciones_ayuda_humanitaria` | 7 | id_aprobacion | 2 |
| `aprobaciones_solicitud` | 7 | id_aprobacion | 2 |
| `bitacora` | 9 | id_bitacora | 2 |
| `cat_almacen` | 7 | id_almacen | 1 |
| `cat_articulo` | 11 | id_articulo | 2 |
| `cat_categoria_ayuda` | 5 | id_categoria_ayuda | 0 |
| `cat_condicion_hogar` | 4 | id_condicion | 0 |
| `cat_enfermedad_cronica` | 5 | id_enfermedad | 0 |
| `cat_estado_evento` | 6 | id_estado_evento | 0 |
| `cat_estado_formulario` | 6 | id_estado_formulario | 0 |
| `cat_estado_rida` | 6 | id_estado_rida | 0 |
| `cat_etapa_solicitud` | 5 | id_etapa | 0 |
| `cat_insumo_rehabilitacion` | 7 | id_insumo | 1 |
| `cat_modalidad` | 7 | id_modalidad | 0 |
| `cat_parentesco` | 4 | id_parentesco | 0 |
| `cat_requisito` | 9 | id_requisito | 2 |
| `cat_sector` | 4 | id_sector | 0 |
| `cat_tipo_albergue` | 2 | id_cat_tipo_albergue | 0 |
| `cat_tipo_discapacidad` | 5 | id_discapacidad | 0 |
| `cat_tipo_rehabilitacion` | 6 | id_tipo_rehabilitacion | 1 |
| `cat_unidad_medida` | 4 | id_unidad_medida | 0 |
| `cat_unidad_militar` | 5 | id_unidad | 0 |
| `comando_incidente` | 6 | id_comando | 1 |
| `contratacion` | 9 | id_contratacion | 3 |
| `detalle_parametro_kit` | 6 | id_detalle_regla | 2 |
| `ejecucion_calculo` | 6 | id_calculo | 1 |
| `ejecucion_calculo_detalle` | 8 | id_detalle | 5 |
| `entrega` | 26 | id_entrega | 6 |
| `entrega_beneficiario` | 26 | id_entrega_beneficiario | 5 |
| `entrega_detalle` | 11 | id_detalle | 2 |
| `evento_rida` | 10 | id_evento_rida | 4 |
| `familia` | 9 | id_familia | 4 |
| `formulario_rida` | 8 | id_formulario | 5 |
| `integrante` | 19 | id_integrante | 4 |
| `necesidad` | 15 | id_necesidad | 4 |
| `proforma` | 8 | id_proforma | 2 |
| `proveedor` | 7 | id_proveedor | 0 |
| `proyecto` | 16 | id_proyecto | 2 |
| `regla_calculo_kit` | 16 | id_regla | 0 |
| `regla_calculo_version` | 6 | id_version | 1 |
| `regla_necesidad` | 13 | id_regla_necesidad | 2 |
| `requerimiento_umee` | 7 | id_requerimiento | 2 |
| `solicitud` | 10 | id_solicitud | 5 |
| `solicitud_articulo` | 11 | id_solicitud_articulo | 3 |
| `solicitud_documento` | 9 | id_solicitud_documento | 5 |
| `solicitud_evaluacion` | 5 | id_solicitud_evaluacion | 2 |
| `ubicacion_familia` | 8 | id_ubicacion_familia | 2 |

> Diagrama generado desde la BD en vivo. Los nodos muestran solo PK/FK;
> el detalle completo está en `diccionario_rida.md`.
