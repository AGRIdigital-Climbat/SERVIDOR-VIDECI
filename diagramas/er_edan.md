# Esquema `edan`

28 tablas.

```mermaid
erDiagram
  edan__aprobaciones_edan {
    bigint id_aprobacion PK
    bigint id_edan FK
    integer id_usuario_ultima_accion FK
    integer id_usuario_aprobacion FK
    integer id_usuario_devolucion FK
  }
  edan__dispositivo_sync {
    uuid id_dispositivo PK
  }
  edan__edan {
    bigint id_edan PK
    integer id_provincia FK
    integer id_tipo_evento FK
    integer id_estado FK
    integer id_usuario_alcalde FK
    integer id_usuario_ugr FK
    bigint id_importacion FK
  }
  edan__edan_importacion_log {
    bigint id_importacion PK
    integer id_usuario FK
  }
  edan__edan_localidades {
    integer id_edan_localidad PK
    bigint id_edan FK
    integer id_tipo_localidad FK
    integer id_edan_localidad_estado FK
    integer id_tipo_evento FK
    integer id_departamento FK
    integer id_provincia FK
    integer id_municipio FK
    integer id_usuario FK
    bigint id_importacion FK
    uuid uuid_edan FK
  }
  edan__edan_localidades_danos_agricultura {
    integer id_dano_agricultura PK
    bigint id_edan_localidad FK
    integer id_cultivo FK
    uuid uuid_edan_localidad FK
  }
  edan__edan_localidades_danos_infra_publica {
    integer id_dano_infra PK
    bigint id_edan_localidad FK
    uuid uuid_edan_localidad FK
  }
  edan__edan_localidades_danos_pecuario {
    integer id_dano_pecuario PK
    bigint id_edan_localidad FK
    integer id_especie FK
    uuid uuid_edan_localidad FK
  }
  edan__edan_localidades_danos_viales {
    integer id_dano_vial PK
    bigint id_edan_localidad FK
    uuid uuid_edan_localidad FK
  }
  edan__edan_localidades_danos_vivienda {
    integer id_dano_vivienda PK
    bigint id_edan_localidad FK
    uuid uuid_edan_localidad FK
  }
  edan__edan_localidades_estado {
    integer id_edan_localidad_estado PK
  }
  edan__edan_localidades_impacto_poblacion {
    bigint id_edan_localidad FK
    integer id_impacto_poblacion PK
    integer id_grupo_etario FK
    uuid uuid_edan_localidad FK
  }
  edan__edan_localidades_infra_productiva {
    integer id_infra_productiva PK
    bigint id_edan_localidad FK
    uuid uuid_edan_localidad FK
  }
  edan__edan_localidades_necesidades_humanitarias {
    bigint id_edan_localidad PK
    uuid uuid_edan_localidad FK
  }
  edan__edan_localidades_primera_respuesta {
    bigint id_edan_localidad PK
    uuid uuid_edan_localidad FK
  }
  edan__edan_localidades_proteccion {
    bigint id_edan_localidad FK
    integer id_grupo_vulnerable PK
    integer id_grupo_vulnerable_catalogo FK
    uuid uuid_edan_localidad FK
  }
  edan__edan_localidades_salud_establecimientos {
    integer id_establecimiento_salud PK
    bigint id_edan_localidad FK
    uuid uuid_edan_localidad FK
  }
  edan__edan_localidades_salud_necesidades {
    bigint id_edan_localidad PK
    uuid uuid_edan_localidad FK
  }
  edan__edan_localidades_servicios_basicos {
    integer id_servicio_basico PK
    bigint id_edan_localidad FK
    uuid uuid_edan_localidad FK
  }
  edan__edan_localidades_unidades_educativas {
    integer id_unidad_educativa PK
    bigint id_edan_localidad FK
    uuid uuid_edan_localidad FK
  }
  edan__edan_localidades_viviendas {
    bigint id_vivienda PK
    bigint id_dano_vivienda FK
  }
  edan__estado_edan {
    integer id_estado PK
  }
  edan__fotografias {
    bigint id_fotografia PK
    bigint id_edan_localidad FK
  }
  edan__grupo_etario {
    integer id_grupo_etario PK
  }
  edan__grupo_vulnerable {
    integer id_grupo_vulnerable PK
  }
  edan__registro_borrado {
    uuid id PK
  }
  edan__tipo_evento {
    integer id_tipo_evento PK
  }
  edan__tipo_localidad {
    integer id_tipo_localidad PK
  }
  shared__cultivo {
    integer id PK
  }
  shared__departamento {
    integer id PK
  }
  shared__municipio {
    integer id PK
  }
  shared__pecuario {
    integer id PK
  }
  shared__provincia {
    integer id PK
  }
  usuarios__usuario {
    integer id_usuario PK
  }
  edan__aprobaciones_edan }o--|| edan__edan : "id_edan"
  edan__aprobaciones_edan }o--|| usuarios__usuario : "id_usuario_devolucion"
  edan__aprobaciones_edan }o--|| usuarios__usuario : "id_usuario_aprobacion"
  edan__aprobaciones_edan }o--|| usuarios__usuario : "id_usuario_ultima_accion"
  edan__edan }o--|| edan__edan_importacion_log : "id_importacion"
  edan__edan }o--|| edan__estado_edan : "id_estado"
  edan__edan }o--|| edan__tipo_evento : "id_tipo_evento"
  edan__edan }o--|| shared__provincia : "id_provincia"
  edan__edan }o--|| usuarios__usuario : "id_usuario_ugr"
  edan__edan }o--|| usuarios__usuario : "id_usuario_alcalde"
  edan__edan_importacion_log }o--|| usuarios__usuario : "id_usuario"
  edan__edan_localidades }o--|| edan__edan : "id_edan"
  edan__edan_localidades }o--|| edan__edan : "uuid_edan"
  edan__edan_localidades }o--|| edan__edan_importacion_log : "id_importacion"
  edan__edan_localidades }o--|| edan__edan_localidades_estado : "id_edan_localidad_estado"
  edan__edan_localidades }o--|| edan__tipo_evento : "id_tipo_evento"
  edan__edan_localidades }o--|| edan__tipo_localidad : "id_tipo_localidad"
  edan__edan_localidades }o--|| shared__departamento : "id_departamento"
  edan__edan_localidades }o--|| shared__municipio : "id_municipio"
  edan__edan_localidades }o--|| shared__provincia : "id_provincia"
  edan__edan_localidades }o--|| usuarios__usuario : "id_usuario"
  edan__edan_localidades_danos_agricultura }o--|| edan__edan_localidades : "uuid_edan_localidad"
  edan__edan_localidades_danos_agricultura }o--|| edan__edan_localidades : "id_edan_localidad"
  edan__edan_localidades_danos_agricultura }o--|| shared__cultivo : "id_cultivo"
  edan__edan_localidades_danos_infra_publica }o--|| edan__edan_localidades : "uuid_edan_localidad"
  edan__edan_localidades_danos_infra_publica }o--|| edan__edan_localidades : "id_edan_localidad"
  edan__edan_localidades_danos_pecuario }o--|| edan__edan_localidades : "uuid_edan_localidad"
  edan__edan_localidades_danos_pecuario }o--|| edan__edan_localidades : "id_edan_localidad"
  edan__edan_localidades_danos_pecuario }o--|| shared__pecuario : "id_especie"
  edan__edan_localidades_danos_viales }o--|| edan__edan_localidades : "id_edan_localidad"
  edan__edan_localidades_danos_viales }o--|| edan__edan_localidades : "uuid_edan_localidad"
  edan__edan_localidades_danos_vivienda }o--|| edan__edan_localidades : "uuid_edan_localidad"
  edan__edan_localidades_danos_vivienda }o--|| edan__edan_localidades : "id_edan_localidad"
  edan__edan_localidades_impacto_poblacion }o--|| edan__edan_localidades : "uuid_edan_localidad"
  edan__edan_localidades_impacto_poblacion }o--|| edan__edan_localidades : "id_edan_localidad"
  edan__edan_localidades_impacto_poblacion }o--|| edan__grupo_etario : "id_grupo_etario"
  edan__edan_localidades_infra_productiva }o--|| edan__edan_localidades : "uuid_edan_localidad"
  edan__edan_localidades_infra_productiva }o--|| edan__edan_localidades : "id_edan_localidad"
  edan__edan_localidades_necesidades_humanitarias }o--|| edan__edan_localidades : "id_edan_localidad"
  edan__edan_localidades_necesidades_humanitarias }o--|| edan__edan_localidades : "uuid_edan_localidad"
  edan__edan_localidades_primera_respuesta }o--|| edan__edan_localidades : "uuid_edan_localidad"
  edan__edan_localidades_primera_respuesta }o--|| edan__edan_localidades : "id_edan_localidad"
  edan__edan_localidades_proteccion }o--|| edan__edan_localidades : "uuid_edan_localidad"
  edan__edan_localidades_proteccion }o--|| edan__edan_localidades : "id_edan_localidad"
  edan__edan_localidades_proteccion }o--|| edan__grupo_vulnerable : "id_grupo_vulnerable_catalogo"
  edan__edan_localidades_salud_establecimientos }o--|| edan__edan_localidades : "uuid_edan_localidad"
  edan__edan_localidades_salud_establecimientos }o--|| edan__edan_localidades : "id_edan_localidad"
  edan__edan_localidades_salud_necesidades }o--|| edan__edan_localidades : "uuid_edan_localidad"
  edan__edan_localidades_salud_necesidades }o--|| edan__edan_localidades : "id_edan_localidad"
  edan__edan_localidades_servicios_basicos }o--|| edan__edan_localidades : "id_edan_localidad"
  edan__edan_localidades_servicios_basicos }o--|| edan__edan_localidades : "uuid_edan_localidad"
  edan__edan_localidades_unidades_educativas }o--|| edan__edan_localidades : "id_edan_localidad"
  edan__edan_localidades_unidades_educativas }o--|| edan__edan_localidades : "uuid_edan_localidad"
  edan__edan_localidades_viviendas }o--|| edan__edan_localidades_danos_vivienda : "id_dano_vivienda"
  edan__fotografias }o--|| edan__edan_localidades : "id_edan_localidad"
```

## Tablas

| Tabla | Columnas | PK | FK |
|---|---|---|---|
| `aprobaciones_edan` | 11 | id_aprobacion | 4 |
| `dispositivo_sync` | 5 | id_dispositivo | 0 |
| `edan` | 25 | id_edan | 6 |
| `edan_importacion_log` | 11 | id_importacion | 1 |
| `edan_localidades` | 49 | id_edan_localidad | 10 |
| `edan_localidades_danos_agricultura` | 16 | id_dano_agricultura | 3 |
| `edan_localidades_danos_infra_publica` | 15 | id_dano_infra | 2 |
| `edan_localidades_danos_pecuario` | 16 | id_dano_pecuario | 3 |
| `edan_localidades_danos_viales` | 18 | id_dano_vial | 2 |
| `edan_localidades_danos_vivienda` | 15 | id_dano_vivienda | 2 |
| `edan_localidades_estado` | 4 | id_edan_localidad_estado | 0 |
| `edan_localidades_impacto_poblacion` | 12 | id_impacto_poblacion | 3 |
| `edan_localidades_infra_productiva` | 13 | id_infra_productiva | 2 |
| `edan_localidades_necesidades_humanitarias` | 24 | id_edan_localidad | 2 |
| `edan_localidades_primera_respuesta` | 10 | id_edan_localidad | 2 |
| `edan_localidades_proteccion` | 15 | id_grupo_vulnerable | 3 |
| `edan_localidades_salud_establecimientos` | 18 | id_establecimiento_salud | 2 |
| `edan_localidades_salud_necesidades` | 9 | id_edan_localidad | 2 |
| `edan_localidades_servicios_basicos` | 15 | id_servicio_basico | 2 |
| `edan_localidades_unidades_educativas` | 21 | id_unidad_educativa | 2 |
| `edan_localidades_viviendas` | 10 | id_vivienda | 1 |
| `estado_edan` | 4 | id_estado | 0 |
| `fotografias` | 12 | id_fotografia | 1 |
| `grupo_etario` | 6 | id_grupo_etario | 0 |
| `grupo_vulnerable` | 6 | id_grupo_vulnerable | 0 |
| `registro_borrado` | 6 | id | 0 |
| `tipo_evento` | 5 | id_tipo_evento | 0 |
| `tipo_localidad` | 4 | id_tipo_localidad | 0 |

> Diagrama generado desde la BD en vivo. Los nodos muestran solo PK/FK;
> el detalle completo está en `diccionario_edan.md`.
