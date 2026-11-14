# Esquema `motor_ia`

8 tablas.

```mermaid
erDiagram
  motor_ia__chunks {
    integer id PK
    integer documento_id FK
  }
  motor_ia__documentos {
    integer id PK
    integer tipo_id FK
  }
  motor_ia__grupo_documentos {
    integer id PK
  }
  motor_ia__grupo_documentos_items {
    integer grupo_id PK
    integer documento_id PK
  }
  motor_ia__proveedores_llm {
    integer id PK
  }
  motor_ia__tipos_documento {
    integer id PK
  }
  motor_ia__uso_embeddings {
    integer id PK
  }
  motor_ia__uso_llm {
    integer id PK
    integer proveedor_id FK
  }
  motor_ia__chunks }o--|| motor_ia__documentos : "documento_id"
  motor_ia__documentos }o--|| motor_ia__tipos_documento : "tipo_id"
  motor_ia__grupo_documentos_items }o--|| motor_ia__documentos : "documento_id"
  motor_ia__grupo_documentos_items }o--|| motor_ia__grupo_documentos : "grupo_id"
  motor_ia__uso_llm }o--|| motor_ia__proveedores_llm : "proveedor_id"
```

## Tablas

| Tabla | Columnas | PK | FK |
|---|---|---|---|
| `chunks` | 6 | id | 1 |
| `documentos` | 9 | id | 1 |
| `grupo_documentos` | 4 | id | 0 |
| `grupo_documentos_items` | 2 | grupo_id, documento_id | 2 |
| `proveedores_llm` | 10 | id | 0 |
| `tipos_documento` | 4 | id | 0 |
| `uso_embeddings` | 12 | id | 0 |
| `uso_llm` | 10 | id | 1 |

> Diagrama generado desde la BD en vivo. Los nodos muestran solo PK/FK;
> el detalle completo está en `diccionario_motor_ia.md`.
