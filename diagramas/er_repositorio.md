# Esquema `repositorio`

2 tablas.

```mermaid
erDiagram
  repositorio__documentos {
    bigint id_documento PK
    bigint id_edan FK
    integer id_tipo_documento FK
    integer id_usuario_subio FK
    integer id_municipio FK
    integer id_departamento FK
    integer id_provincia FK
    integer id_evento_rida FK
  }
  repositorio__tipo_documento {
    integer id_tipo_documento PK
  }
  edan__edan {
    bigint id_edan PK
  }
  rida__evento_rida {
    integer id_evento_rida PK
  }
  shared__departamento {
    integer id PK
  }
  shared__municipio {
    integer id PK
  }
  shared__provincia {
    integer id PK
  }
  usuarios__usuario {
    integer id_usuario PK
  }
  repositorio__documentos }o--|| edan__edan : "id_edan"
  repositorio__documentos }o--|| repositorio__tipo_documento : "id_tipo_documento"
  repositorio__documentos }o--|| rida__evento_rida : "id_evento_rida"
  repositorio__documentos }o--|| shared__departamento : "id_departamento"
  repositorio__documentos }o--|| shared__municipio : "id_municipio"
  repositorio__documentos }o--|| shared__provincia : "id_provincia"
  repositorio__documentos }o--|| usuarios__usuario : "id_usuario_subio"
```

## Tablas

| Tabla | Columnas | PK | FK |
|---|---|---|---|
| `documentos` | 20 | id_documento | 7 |
| `tipo_documento` | 9 | id_tipo_documento | 0 |

> Diagrama generado desde la BD en vivo. Los nodos muestran solo PK/FK;
> el detalle completo está en `diccionario_repositorio.md`.
