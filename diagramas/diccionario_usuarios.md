# Diccionario de datos — `usuarios`

## `usuarios.accion`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_accion` | `integer` | NO | nextval('usuarios.accion_id_accion_se... | ✔ |  |
| 2 | `codigo` | `character varying(20)` | NO |  |  |  |
| 3 | `nombre` | `character varying(50)` | NO |  |  |  |

## `usuarios.aplicacion`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_aplicacion` | `integer` | NO | nextval('usuarios.aplicacion_id_aplic... | ✔ |  |
| 2 | `codigo` | `character varying(20)` | NO |  |  |  |
| 3 | `nombre` | `character varying(100)` | NO |  |  |  |
| 4 | `descripcion` | `character varying(255)` | sí |  |  |  |
| 5 | `activo` | `boolean` | sí | true |  |  |

## `usuarios.auditoria`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_auditoria` | `bigint` | NO | nextval('usuarios.auditoria_id_audito... | ✔ |  |
| 2 | `id_usuario` | `integer` | sí |  |  |  |
| 3 | `id_aplicacion` | `integer` | sí |  |  |  |
| 4 | `accion` | `character varying(100)` | NO |  |  |  |
| 5 | `detalle` | `jsonb` | sí |  |  |  |
| 6 | `ip_origen` | `character varying(50)` | sí |  |  |  |
| 7 | `fecha` | `timestamp without time zone` | sí | CURRENT_TIMESTAMP |  |  |
| 8 | `modulo` | `character varying(100)` | sí |  |  |  |

## `usuarios.permiso`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_permiso` | `integer` | NO | nextval('usuarios.permiso_id_permiso_... | ✔ |  |
| 2 | `id_rol` | `integer` | NO |  |  | ✔ |
| 3 | `id_aplicacion` | `integer` | NO |  |  | ✔ |
| 4 | `id_accion` | `integer` | NO |  |  | ✔ |

## `usuarios.rol`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_rol` | `integer` | NO | nextval('usuarios.rol_id_rol_seq'::re... | ✔ |  |
| 2 | `nombre` | `character varying(50)` | NO |  |  |  |
| 3 | `descripcion` | `character varying(255)` | sí |  |  |  |

## `usuarios.sesion`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_sesion` | `integer` | NO | nextval('usuarios.sesion_id_sesion_se... | ✔ |  |
| 2 | `id_usuario` | `integer` | NO |  |  |  |
| 3 | `token` | `text` | NO |  |  |  |
| 4 | `fecha_inicio` | `timestamp without time zone` | sí | CURRENT_TIMESTAMP |  |  |
| 5 | `fecha_expiracion` | `timestamp without time zone` | NO |  |  |  |
| 6 | `ip_origen` | `character varying(50)` | sí |  |  |  |
| 7 | `activo` | `boolean` | sí | true |  |  |

## `usuarios.usuario`

| # | Columna | Tipo | Nulo | Default | PK | FK |
|---|---|---|---|---|---|---|
| 1 | `id_usuario` | `integer` | NO | nextval('usuarios.usuario_id_usuario_... | ✔ |  |
| 2 | `usuario` | `character varying(100)` | NO |  |  |  |
| 3 | `contrasena` | `character varying(255)` | NO |  |  |  |
| 4 | `nombre` | `character varying(200)` | NO |  |  |  |
| 5 | `celular` | `character varying(30)` | sí |  |  |  |
| 6 | `carnet` | `character varying(30)` | sí |  |  |  |
| 7 | `comunidad` | `character varying(200)` | sí |  |  |  |
| 8 | `id_departamento` | `integer` | sí |  |  | ✔ |
| 9 | `id_departamento` | `integer` | sí |  |  | ✔ |
| 10 | `id_departamento` | `integer` | sí |  |  | ✔ |
| 11 | `id_provincia` | `integer` | sí |  |  | ✔ |
| 12 | `id_provincia` | `integer` | sí |  |  | ✔ |
| 13 | `id_provincia` | `integer` | sí |  |  | ✔ |
| 14 | `id_municipio` | `integer` | sí |  |  | ✔ |
| 15 | `id_municipio` | `integer` | sí |  |  | ✔ |
| 16 | `id_municipio` | `integer` | sí |  |  | ✔ |
| 17 | `activo` | `boolean` | sí | true |  |  |
| 18 | `id_rol` | `integer` | sí | 4 |  | ✔ |
| 19 | `correo` | `character varying(200)` | sí |  |  |  |
| 20 | `cargo` | `character varying(200)` | sí |  |  |  |

