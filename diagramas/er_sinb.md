# Esquema `sinb`

28 tablas.

```mermaid
erDiagram
  sinb__agregado_satelital {
    uuid id PK
    uuid id_escena_satelital FK
    text codigo_comunidad FK
  }
  sinb__avisos {
    uuid id PK
    uuid id_categoria FK
    text codigo_comunidad FK
    integer id_municipio FK
    integer id_usuario_subio FK
  }
  sinb__caracteristica {
    uuid id PK
    uuid id_indicador_natural FK
  }
  sinb__categoria_pronostico {
    uuid id PK
  }
  sinb__comportamiento {
    uuid id PK
    uuid id_grupo FK
    uuid id_caracteristica FK
  }
  sinb__escena_satelital {
    uuid id PK
  }
  sinb__escenario {
    uuid id PK
    uuid id_categoria FK
  }
  sinb__escenario_estacional {
    uuid id_pronostico_largo_item PK
    uuid id_escenario PK
  }
  sinb__grupo {
    uuid id PK
  }
  sinb__indicador_foto {
    uuid id PK
    uuid id_indicador_natural FK
    integer id_usuario_subio FK
  }
  sinb__indicador_natural {
    uuid id PK
    uuid id_grupo FK
  }
  sinb__ndvi_procesamiento_log {
    uuid id PK
  }
  sinb__observador_indice {
    uuid id PK
    integer id_usuario FK
    uuid id_indicador_natural FK
  }
  sinb__pronostico_corto {
    uuid id PK
    uuid id_categoria FK
    integer id_usuario_subio FK
    integer id_municipio FK
    character varying codigo_comunidad FK
  }
  sinb__pronostico_corto_observador {
    uuid id_pronostico_corto PK
    integer id_usuario PK
  }
  sinb__pronostico_diario_municipal {
    uuid id PK
    integer id_municipio FK
  }
  sinb__pronostico_hourly_punto {
    uuid id PK
    uuid id_variable_climatica FK
    integer id_municipio FK
  }
  sinb__pronostico_largo {
    uuid id PK
    integer id_usuario_subio FK
    integer id_municipio FK
    uuid id_grupo FK
    uuid id_grupo FK
    uuid id_indicador_natural FK
    uuid id_indicador_natural FK
    uuid id_indicador_natural FK
    uuid id_caracteristica FK
    uuid id_caracteristica FK
    uuid id_caracteristica FK
    uuid id_comportamiento FK
    uuid id_comportamiento FK
    character varying codigo_comunidad FK
  }
  sinb__pronostico_largo_item {
    uuid id PK
    uuid id_pronostico_largo FK
    uuid id_categoria FK
  }
  sinb__pronostico_largo_observador {
    uuid id_pronostico_largo PK
    integer id_usuario PK
  }
  sinb__pronostico_largo_recomendacion {
    uuid id PK
    uuid id_pronostico_largo FK
  }
  sinb__pronostico_minutely_cache {
    uuid id PK
    integer id_municipio FK
  }
  sinb__registro_borrado {
    uuid id PK
    integer id_usuario FK
  }
  sinb__serie_ndvi_comunidad {
    uuid id PK
    text codigo_comunidad FK
  }
  sinb__significado {
    uuid id PK
    uuid id_grupo FK
    uuid id_comportamiento FK
  }
  sinb__variable_climatica {
    uuid id PK
  }
  sinb__verificacion_pronostico {
    uuid id PK
    uuid id_pronostico_largo FK
    uuid id_pronostico_corto FK
    uuid id_variable_climatica FK
    text codigo_comunidad FK
    integer verificado_por FK
  }
  sinb__zona_geografica {
    uuid id PK
  }
  shared__comunidades {
    text codigo_ine PK
  }
  shared__municipio {
    integer id PK
  }
  usuarios__usuario {
    integer id_usuario PK
  }
  sinb__agregado_satelital }o--|| shared__comunidades : "codigo_comunidad"
  sinb__agregado_satelital }o--|| sinb__escena_satelital : "id_escena_satelital"
  sinb__avisos }o--|| shared__comunidades : "codigo_comunidad"
  sinb__avisos }o--|| shared__municipio : "id_municipio"
  sinb__avisos }o--|| sinb__categoria_pronostico : "id_categoria"
  sinb__avisos }o--|| usuarios__usuario : "id_usuario_subio"
  sinb__caracteristica }o--|| sinb__indicador_natural : "id_indicador_natural"
  sinb__comportamiento }o--|| sinb__caracteristica : "id_caracteristica"
  sinb__comportamiento }o--|| sinb__grupo : "id_grupo"
  sinb__escenario }o--|| sinb__categoria_pronostico : "id_categoria"
  sinb__escenario_estacional }o--|| sinb__escenario : "id_escenario"
  sinb__escenario_estacional }o--|| sinb__pronostico_largo_item : "id_pronostico_largo_item"
  sinb__indicador_foto }o--|| sinb__indicador_natural : "id_indicador_natural"
  sinb__indicador_foto }o--|| usuarios__usuario : "id_usuario_subio"
  sinb__indicador_natural }o--|| sinb__grupo : "id_grupo"
  sinb__observador_indice }o--|| sinb__indicador_natural : "id_indicador_natural"
  sinb__observador_indice }o--|| usuarios__usuario : "id_usuario"
  sinb__pronostico_corto }o--|| shared__comunidades : "codigo_comunidad"
  sinb__pronostico_corto }o--|| shared__municipio : "id_municipio"
  sinb__pronostico_corto }o--|| sinb__categoria_pronostico : "id_categoria"
  sinb__pronostico_corto }o--|| usuarios__usuario : "id_usuario_subio"
  sinb__pronostico_corto_observador }o--|| sinb__pronostico_corto : "id_pronostico_corto"
  sinb__pronostico_corto_observador }o--|| usuarios__usuario : "id_usuario"
  sinb__pronostico_diario_municipal }o--|| shared__municipio : "id_municipio"
  sinb__pronostico_hourly_punto }o--|| shared__municipio : "id_municipio"
  sinb__pronostico_hourly_punto }o--|| sinb__variable_climatica : "id_variable_climatica"
  sinb__pronostico_largo }o--|| shared__comunidades : "codigo_comunidad"
  sinb__pronostico_largo }o--|| shared__municipio : "id_municipio"
  sinb__pronostico_largo }o--|| sinb__caracteristica : "id_caracteristica"
  sinb__pronostico_largo }o--|| sinb__caracteristica : "id_caracteristica,id_indicador_natural"
  sinb__pronostico_largo }o--|| sinb__comportamiento : "id_comportamiento"
  sinb__pronostico_largo }o--|| sinb__comportamiento : "id_comportamiento,id_caracteristica"
  sinb__pronostico_largo }o--|| sinb__grupo : "id_grupo"
  sinb__pronostico_largo }o--|| sinb__indicador_natural : "id_indicador_natural"
  sinb__pronostico_largo }o--|| sinb__indicador_natural : "id_indicador_natural,id_grupo"
  sinb__pronostico_largo }o--|| usuarios__usuario : "id_usuario_subio"
  sinb__pronostico_largo_item }o--|| sinb__categoria_pronostico : "id_categoria"
  sinb__pronostico_largo_item }o--|| sinb__pronostico_largo : "id_pronostico_largo"
  sinb__pronostico_largo_observador }o--|| sinb__pronostico_largo : "id_pronostico_largo"
  sinb__pronostico_largo_observador }o--|| usuarios__usuario : "id_usuario"
  sinb__pronostico_largo_recomendacion }o--|| sinb__pronostico_largo : "id_pronostico_largo"
  sinb__pronostico_minutely_cache }o--|| shared__municipio : "id_municipio"
  sinb__registro_borrado }o--|| usuarios__usuario : "id_usuario"
  sinb__serie_ndvi_comunidad }o--|| shared__comunidades : "codigo_comunidad"
  sinb__significado }o--|| sinb__comportamiento : "id_comportamiento"
  sinb__significado }o--|| sinb__grupo : "id_grupo"
  sinb__verificacion_pronostico }o--|| shared__comunidades : "codigo_comunidad"
  sinb__verificacion_pronostico }o--|| sinb__pronostico_corto : "id_pronostico_corto"
  sinb__verificacion_pronostico }o--|| sinb__pronostico_largo : "id_pronostico_largo"
  sinb__verificacion_pronostico }o--|| sinb__variable_climatica : "id_variable_climatica"
  sinb__verificacion_pronostico }o--|| usuarios__usuario : "verificado_por"
```

## Tablas

| Tabla | Columnas | PK | FK |
|---|---|---|---|
| `agregado_satelital` | 10 | id | 2 |
| `avisos` | 13 | id | 4 |
| `caracteristica` | 5 | id | 1 |
| `categoria_pronostico` | 4 | id | 0 |
| `comportamiento` | 6 | id | 2 |
| `escena_satelital` | 10 | id | 0 |
| `escenario` | 7 | id | 1 |
| `escenario_estacional` | 4 | id_pronostico_largo_item, id_escenario | 2 |
| `grupo` | 7 | id | 0 |
| `indicador_foto` | 7 | id | 2 |
| `indicador_natural` | 10 | id | 1 |
| `ndvi_procesamiento_log` | 12 | id | 0 |
| `observador_indice` | 6 | id | 2 |
| `pronostico_corto` | 15 | id | 4 |
| `pronostico_corto_observador` | 4 | id_pronostico_corto, id_usuario | 2 |
| `pronostico_diario_municipal` | 19 | id | 1 |
| `pronostico_hourly_punto` | 10 | id | 2 |
| `pronostico_largo` | 28 | id | 10 |
| `pronostico_largo_item` | 10 | id | 2 |
| `pronostico_largo_observador` | 4 | id_pronostico_largo, id_usuario | 2 |
| `pronostico_largo_recomendacion` | 5 | id | 1 |
| `pronostico_minutely_cache` | 9 | id | 1 |
| `registro_borrado` | 7 | id | 1 |
| `serie_ndvi_comunidad` | 10 | id | 1 |
| `significado` | 7 | id | 2 |
| `variable_climatica` | 6 | id | 0 |
| `verificacion_pronostico` | 14 | id | 5 |
| `zona_geografica` | 5 | id | 0 |

> Diagrama generado desde la BD en vivo. Los nodos muestran solo PK/FK;
> el detalle completo está en `diccionario_sinb.md`.
