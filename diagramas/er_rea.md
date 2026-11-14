# Esquema `rea`

4 tablas.

```mermaid
erDiagram
  rea__afectacion_categoria {
    integer id_categoria PK
  }
  rea__estado_reporte {
    integer id_estado PK
  }
  rea__reporte_afectacion {
    integer id_reporte PK
    integer id_categoria PK
  }
  rea__reporte_evento {
    integer id_reporte PK
    integer id_usuario FK
    integer id_departamento FK
    integer id_provincia FK
    integer id_municipio FK
    integer id_tipo_evento FK
    integer id_estado FK
    bigint id_edan FK
  }
  edan__edan {
    bigint id_edan PK
  }
  edan__tipo_evento {
    integer id_tipo_evento PK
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
  rea__reporte_afectacion }o--|| rea__afectacion_categoria : "id_categoria"
  rea__reporte_afectacion }o--|| rea__reporte_evento : "id_reporte"
  rea__reporte_evento }o--|| edan__edan : "id_edan"
  rea__reporte_evento }o--|| edan__tipo_evento : "id_tipo_evento"
  rea__reporte_evento }o--|| rea__estado_reporte : "id_estado"
  rea__reporte_evento }o--|| shared__departamento : "id_departamento"
  rea__reporte_evento }o--|| shared__municipio : "id_municipio"
  rea__reporte_evento }o--|| shared__provincia : "id_provincia"
  rea__reporte_evento }o--|| usuarios__usuario : "id_usuario"
```

## Tablas

| Tabla | Columnas | PK | FK |
|---|---|---|---|
| `afectacion_categoria` | 4 | id_categoria | 0 |
| `estado_reporte` | 4 | id_estado | 0 |
| `reporte_afectacion` | 2 | id_reporte, id_categoria | 2 |
| `reporte_evento` | 16 | id_reporte | 7 |

> Diagrama generado desde la BD en vivo. Los nodos muestran solo PK/FK;
> el detalle completo está en `diccionario_rea.md`.
