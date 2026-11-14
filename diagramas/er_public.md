# Esquema `public`

1 tablas.

```mermaid
erDiagram
  public__spatial_ref_sys {
    integer srid PK
  }
```

## Tablas

| Tabla | Columnas | PK | FK |
|---|---|---|---|
| `spatial_ref_sys` | 5 | srid | 0 |

> Diagrama generado desde la BD en vivo. Los nodos muestran solo PK/FK;
> el detalle completo está en `diccionario_public.md`.
