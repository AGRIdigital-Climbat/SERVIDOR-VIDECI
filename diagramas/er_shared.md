# Esquema `shared`

7 tablas.

```mermaid
erDiagram
  shared__comunidades {
    text codigo_ine PK
    integer id_municipio FK
  }
  shared__cultivo {
    integer id PK
  }
  shared__departamento {
    integer id PK
  }
  shared__manzanos {
    text codigo_ine PK
    integer id_municipio FK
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
  shared__comunidades }o--|| shared__municipio : "id_municipio"
  shared__manzanos }o--|| shared__municipio : "id_municipio"
```

## Tablas

| Tabla | Columnas | PK | FK |
|---|---|---|---|
| `comunidades` | 12 | codigo_ine | 1 |
| `cultivo` | 3 | id | 0 |
| `departamento` | 3 | id | 0 |
| `manzanos` | 12 | codigo_ine | 1 |
| `municipio` | 6 | id | 0 |
| `pecuario` | 3 | id | 0 |
| `provincia` | 4 | id | 0 |

> Diagrama generado desde la BD en vivo. Los nodos muestran solo PK/FK;
> el detalle completo está en `diccionario_shared.md`.
