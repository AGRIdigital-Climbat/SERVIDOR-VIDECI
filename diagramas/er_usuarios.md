# Esquema `usuarios`

7 tablas.

```mermaid
erDiagram
  usuarios__accion {
    integer id_accion PK
  }
  usuarios__aplicacion {
    integer id_aplicacion PK
  }
  usuarios__auditoria {
    bigint id_auditoria PK
  }
  usuarios__permiso {
    integer id_permiso PK
    integer id_rol FK
    integer id_aplicacion FK
    integer id_accion FK
  }
  usuarios__rol {
    integer id_rol PK
  }
  usuarios__sesion {
    integer id_sesion PK
  }
  usuarios__usuario {
    integer id_usuario PK
    integer id_departamento FK
    integer id_departamento FK
    integer id_departamento FK
    integer id_provincia FK
    integer id_provincia FK
    integer id_provincia FK
    integer id_municipio FK
    integer id_municipio FK
    integer id_municipio FK
    integer id_rol FK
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
  usuarios__permiso }o--|| usuarios__accion : "id_accion"
  usuarios__permiso }o--|| usuarios__aplicacion : "id_aplicacion"
  usuarios__permiso }o--|| usuarios__rol : "id_rol"
  usuarios__usuario }o--|| shared__departamento : "id_departamento"
  usuarios__usuario }o--|| shared__municipio : "id_municipio"
  usuarios__usuario }o--|| shared__municipio : "id_provincia,id_municipio"
  usuarios__usuario }o--|| shared__municipio : "id_departamento,id_municipio"
  usuarios__usuario }o--|| shared__provincia : "id_departamento,id_provincia"
  usuarios__usuario }o--|| shared__provincia : "id_provincia"
  usuarios__usuario }o--|| usuarios__rol : "id_rol"
```

## Tablas

| Tabla | Columnas | PK | FK |
|---|---|---|---|
| `accion` | 3 | id_accion | 0 |
| `aplicacion` | 5 | id_aplicacion | 0 |
| `auditoria` | 8 | id_auditoria | 0 |
| `permiso` | 4 | id_permiso | 3 |
| `rol` | 3 | id_rol | 0 |
| `sesion` | 7 | id_sesion | 0 |
| `usuario` | 20 | id_usuario | 7 |

> Diagrama generado desde la BD en vivo. Los nodos muestran solo PK/FK;
> el detalle completo está en `diccionario_usuarios.md`.
