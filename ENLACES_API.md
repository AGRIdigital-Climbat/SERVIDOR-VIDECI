# Enlaces de la API SINAGERSAT

Base: `http://<IP-DEL-HOST>:8080`  (dentro del contenedor: `http://127.0.0.1:8080`)

Total: 464 rutas, 728 operaciones.

| Grupo | Rutas |
|---|---|
| `/` | 1 |
| `/health` | 1 |
| `api/v1/auth` | 5 |
| `api/v1/edan` | 58 |
| `api/v1/repositorio` | 9 |
| `api/v1/shared` | 34 |
| `api/v1/upload` | 2 |
| `api/v1/usuarios` | 17 |
| `api/v2/auth` | 5 |
| `api/v2/ayuda-humanitaria` | 31 |
| `api/v2/edan` | 100 |
| `api/v2/firma-digital` | 3 |
| `api/v2/motor-ia` | 20 |
| `api/v2/ndvi` | 11 |
| `api/v2/repositorio` | 9 |
| `api/v2/rida` | 56 |
| `api/v2/shared` | 34 |
| `api/v2/sinb` | 49 |
| `api/v2/upload` | 2 |
| `api/v2/usuarios` | 17 |

## `/`

- `GET` /

## `/health`

- `GET` /health

## `api/v1/auth`

- `POST` /api/v1/auth/cambiar-contrasena
- `POST` /api/v1/auth/login
- `GET` /api/v1/auth/mis-permisos
- `POST` /api/v1/auth/register
- `POST` /api/v1/auth/verificar-identidad

## `api/v1/edan`

- `GET, POST` /api/v1/edan/
- `POST` /api/v1/edan/consolidar
- `POST` /api/v1/edan/consolidar/auto
- `GET` /api/v1/edan/consolidar/pendientes
- `GET, POST` /api/v1/edan/estados
- `GET, PUT, DELETE` /api/v1/edan/estados/{id}
- `GET, POST` /api/v1/edan/grupo-vulnerable
- `GET, PUT, DELETE` /api/v1/edan/grupo-vulnerable/{id}
- `POST` /api/v1/edan/localidades
- `GET, POST` /api/v1/edan/localidades-estado
- `GET, PUT, DELETE` /api/v1/edan/localidades-estado/{id}
- `GET` /api/v1/edan/localidades/mis-reportes
- `GET` /api/v1/edan/localidades/mis-resumen
- `GET` /api/v1/edan/localidades/municipio/{id_municipio}
- `GET` /api/v1/edan/localidades/municipio/{id_municipio}/resumen
- `POST` /api/v1/edan/localidades/sync
- `GET` /api/v1/edan/localidades/sync/pull
- `PUT, DELETE` /api/v1/edan/localidades/{id_localidad}
- `GET` /api/v1/edan/localidades/{id_localidad}/danos-agricultura
- `POST` /api/v1/edan/localidades/{id_localidad}/danos-agricultura/con-foto
- `GET` /api/v1/edan/localidades/{id_localidad}/danos-infra-publica
- `POST` /api/v1/edan/localidades/{id_localidad}/danos-infra-publica/con-foto
- `GET` /api/v1/edan/localidades/{id_localidad}/danos-pecuarios
- `POST` /api/v1/edan/localidades/{id_localidad}/danos-pecuarios/con-foto
- `GET` /api/v1/edan/localidades/{id_localidad}/danos-viales
- `POST` /api/v1/edan/localidades/{id_localidad}/danos-viales/con-foto
- `GET` /api/v1/edan/localidades/{id_localidad}/danos-vivienda
- `POST` /api/v1/edan/localidades/{id_localidad}/danos-vivienda/con-foto
- `PUT` /api/v1/edan/localidades/{id_localidad}/desconsolidar
- `PUT` /api/v1/edan/localidades/{id_localidad}/estado
- `GET` /api/v1/edan/localidades/{id_localidad}/infra-productiva
- `POST` /api/v1/edan/localidades/{id_localidad}/infra-productiva/con-foto
- `GET, POST` /api/v1/edan/localidades/{id_localidad}/proteccion
- `PUT, DELETE` /api/v1/edan/localidades/{id_localidad}/proteccion/{id_grupo_vulnerable}
- `GET` /api/v1/edan/localidades/{id_localidad}/salud-establecimientos
- `POST` /api/v1/edan/localidades/{id_localidad}/salud-establecimientos/con-foto
- `GET` /api/v1/edan/localidades/{id_localidad}/servicios-basicos
- `POST` /api/v1/edan/localidades/{id_localidad}/servicios-basicos/con-foto
- `GET` /api/v1/edan/localidades/{id_localidad}/unidades-educativas
- `POST` /api/v1/edan/localidades/{id_localidad}/unidades-educativas/con-foto
- `GET` /api/v1/edan/municipios/{id_municipio}/fotos
- `GET` /api/v1/edan/reportes/agricultura
- `GET` /api/v1/edan/reportes/geografico
- `GET` /api/v1/edan/reportes/localidades
- `GET` /api/v1/edan/reportes/mis-reportes
- `GET` /api/v1/edan/reportes/mis-resumen
- `GET` /api/v1/edan/reportes/pecuario
- `GET` /api/v1/edan/reportes/resumen
- `POST` /api/v1/edan/sync
- `GET` /api/v1/edan/sync/pull
- `GET, POST` /api/v1/edan/tipo-evento
- `GET, PUT, DELETE` /api/v1/edan/tipo-evento/{id}
- `GET, POST` /api/v1/edan/tipo-localidad
- `GET, PUT, DELETE` /api/v1/edan/tipo-localidad/{id}
- `GET, PUT, DELETE` /api/v1/edan/{id}
- `PUT` /api/v1/edan/{id}/deshacer
- `GET, POST` /api/v1/edan/{id}/localidades
- `PUT, DELETE` /api/v1/edan/{id}/localidades/{id_localidad}

## `api/v1/repositorio`

- `GET` /api/v1/repositorio/documentos/buscar
- `GET` /api/v1/repositorio/documentos/filtrar
- `GET, PUT, DELETE` /api/v1/repositorio/documentos/{id_documento}
- `GET` /api/v1/repositorio/documentos/{id_documento}/descargar
- `DELETE` /api/v1/repositorio/documentos/{id_documento}/hard
- `POST, GET` /api/v1/repositorio/edan/{id_edan}/documentos
- `POST, GET` /api/v1/repositorio/rida/eventos/{id_evento_rida}/documentos
- `GET, POST` /api/v1/repositorio/tipos
- `GET, PUT, DELETE` /api/v1/repositorio/tipos/{id_tipo}

## `api/v1/shared`

- `GET` /api/v1/shared/censo/poblacion/departamento/{id}
- `GET` /api/v1/shared/censo/poblacion/departamentos
- `GET` /api/v1/shared/censo/poblacion/municipio/{id}
- `GET` /api/v1/shared/censo/poblacion/municipios
- `GET` /api/v1/shared/censo/poblacion/nacional
- `GET` /api/v1/shared/censo/poblacion/provincia/{id}
- `GET` /api/v1/shared/censo/poblacion/provincias
- `GET, POST` /api/v1/shared/comunidades
- `GET` /api/v1/shared/comunidades/geojson
- `GET, PUT, DELETE` /api/v1/shared/comunidades/{codigo_ine}
- `GET` /api/v1/shared/comunidades/{codigo_ine}/geojson
- `GET` /api/v1/shared/comunidades/{codigo_ine}/poblacion
- `GET, POST` /api/v1/shared/cultivos
- `GET` /api/v1/shared/cultivos/grupos
- `GET, PUT, DELETE` /api/v1/shared/cultivos/{id}
- `GET, POST` /api/v1/shared/departamentos
- `GET, PUT, DELETE` /api/v1/shared/departamentos/{id}
- `GET, POST` /api/v1/shared/manzanos
- `GET` /api/v1/shared/manzanos/geojson
- `GET, PUT, DELETE` /api/v1/shared/manzanos/{codigo_ine}
- `GET` /api/v1/shared/manzanos/{codigo_ine}/geojson
- `GET` /api/v1/shared/manzanos/{codigo_ine}/poblacion
- `GET, POST` /api/v1/shared/municipios
- `GET` /api/v1/shared/municipios/geojson
- `GET` /api/v1/shared/municipios/geom
- `GET` /api/v1/shared/municipios/ubicacion
- `GET, PUT, DELETE` /api/v1/shared/municipios/{id}
- `GET` /api/v1/shared/municipios/{id}/geojson
- `GET` /api/v1/shared/municipios/{id}/geom
- `GET, POST` /api/v1/shared/pecuario
- `GET` /api/v1/shared/pecuario/grupos
- `GET, PUT, DELETE` /api/v1/shared/pecuario/{id}
- `GET, POST` /api/v1/shared/provincias
- `GET, PUT, DELETE` /api/v1/shared/provincias/{id}

## `api/v1/upload`

- `POST` /api/v1/upload
- `GET` /api/v1/upload/descargar/{path}

## `api/v1/usuarios`

- `GET, POST` /api/v1/usuarios/
- `GET, POST` /api/v1/usuarios/acciones
- `GET, PUT, DELETE` /api/v1/usuarios/acciones/{id}
- `GET, POST` /api/v1/usuarios/aplicaciones
- `GET, PUT, DELETE` /api/v1/usuarios/aplicaciones/{id}
- `GET` /api/v1/usuarios/auditoria
- `POST` /api/v1/usuarios/importar
- `GET` /api/v1/usuarios/permisos
- `GET` /api/v1/usuarios/permisos/estructura
- `GET` /api/v1/usuarios/permisos/rol/{id_rol}
- `POST, DELETE` /api/v1/usuarios/permisos/{id_rol}/{id_aplicacion}/{id_accion}
- `GET, POST` /api/v1/usuarios/roles
- `PUT` /api/v1/usuarios/roles/{id_rol}/permisos
- `GET, PUT, DELETE` /api/v1/usuarios/roles/{id}
- `GET` /api/v1/usuarios/sesiones
- `GET, PUT, DELETE` /api/v1/usuarios/{id}
- `PUT` /api/v1/usuarios/{id}/cuenta

## `api/v2/auth`

- `POST` /api/v2/auth/cambiar-contrasena
- `POST` /api/v2/auth/login
- `GET` /api/v2/auth/mis-permisos
- `POST` /api/v2/auth/register
- `POST` /api/v2/auth/verificar-identidad

## `api/v2/ayuda-humanitaria`

- `GET` /api/v2/ayuda-humanitaria/aprobacion/cadena
- `POST, GET` /api/v2/ayuda-humanitaria/calculos
- `GET` /api/v2/ayuda-humanitaria/calculos/{id_calculo}
- `GET` /api/v2/ayuda-humanitaria/calculos/{id_calculo}/detalle
- `GET` /api/v2/ayuda-humanitaria/estados
- `GET` /api/v2/ayuda-humanitaria/expedientes
- `GET` /api/v2/ayuda-humanitaria/expedientes/{id_solicitud}
- `POST` /api/v2/ayuda-humanitaria/expedientes/{id_solicitud}/acta-recepcion
- `GET` /api/v2/ayuda-humanitaria/expedientes/{id_solicitud}/aprobacion
- `PUT` /api/v2/ayuda-humanitaria/expedientes/{id_solicitud}/aprobacion/{nivel}
- `PUT` /api/v2/ayuda-humanitaria/expedientes/{id_solicitud}/articulos/{id_articulo}
- `POST` /api/v2/ayuda-humanitaria/expedientes/{id_solicitud}/autorizar
- `POST` /api/v2/ayuda-humanitaria/expedientes/{id_solicitud}/cerrar
- `POST` /api/v2/ayuda-humanitaria/expedientes/{id_solicitud}/despachar
- `POST` /api/v2/ayuda-humanitaria/expedientes/{id_solicitud}/evaluacion
- `POST` /api/v2/ayuda-humanitaria/expedientes/{id_solicitud}/iniciar
- `POST` /api/v2/ayuda-humanitaria/expedientes/{id_solicitud}/motor-calculo
- `POST` /api/v2/ayuda-humanitaria/expedientes/{id_solicitud}/motor-calculo/preview
- `POST` /api/v2/ayuda-humanitaria/expedientes/{id_solicitud}/motor-necesidades
- `POST` /api/v2/ayuda-humanitaria/expedientes/{id_solicitud}/motor-necesidades/preview
- `POST, GET` /api/v2/ayuda-humanitaria/expedientes/{id_solicitud}/orden-despacho
- `POST` /api/v2/ayuda-humanitaria/expedientes/{id_solicitud}/preparar
- `POST` /api/v2/ayuda-humanitaria/expedientes/{id_solicitud}/rechazar
- `GET, POST` /api/v2/ayuda-humanitaria/reglas-calculo
- `PUT, DELETE, GET` /api/v2/ayuda-humanitaria/reglas-calculo/{id_regla}
- `POST` /api/v2/ayuda-humanitaria/reglas-calculo/{id_regla}/publicar
- `POST` /api/v2/ayuda-humanitaria/reglas-calculo/{id_regla}/simular
- `POST` /api/v2/ayuda-humanitaria/reglas-calculo/{id_regla}/validar
- `GET` /api/v2/ayuda-humanitaria/reglas-calculo/{id_regla}/versiones
- `GET, POST` /api/v2/ayuda-humanitaria/reglas-necesidad
- `GET, PUT, DELETE` /api/v2/ayuda-humanitaria/reglas-necesidad/{id_regla_necesidad}

## `api/v2/edan`

- `GET` /api/v2/edan/
- `POST` /api/v2/edan/consolidar
- `POST` /api/v2/edan/consolidar/auto
- `GET` /api/v2/edan/consolidar/pendientes
- `GET, POST` /api/v2/edan/estados
- `GET, PUT, DELETE` /api/v2/edan/estados/{id}
- `POST, GET` /api/v2/edan/formularios
- `PUT, POST` /api/v2/edan/formularios/completo
- `GET` /api/v2/edan/formularios/estados
- `POST, GET` /api/v2/edan/formularios/{uuid_loc}/secciones/danos-vivienda/{uuid_dano}/viviendas
- `PUT, GET, DELETE` /api/v2/edan/formularios/{uuid_loc}/secciones/danos-vivienda/{uuid_dano}/viviendas/{uuid_v}
- `POST, GET` /api/v2/edan/formularios/{uuid_loc}/secciones/{tipo}
- `PUT, GET, DELETE` /api/v2/edan/formularios/{uuid_loc}/secciones/{tipo}/{uuid_fila}
- `PUT, GET, POST, DELETE` /api/v2/edan/formularios/{uuid_ref}
- `GET` /api/v2/edan/formularios/{uuid_ref}/completo
- `POST, GET` /api/v2/edan/fotografias
- `GET, DELETE` /api/v2/edan/fotografias/{uuid_foto}
- `GET` /api/v2/edan/fotografias/{uuid_foto}/descargar
- `GET, POST` /api/v2/edan/grupo-etario
- `GET, PUT, DELETE` /api/v2/edan/grupo-etario/{id}
- `GET, POST` /api/v2/edan/grupo-vulnerable
- `GET, PUT, DELETE` /api/v2/edan/grupo-vulnerable/{id}
- `GET, POST` /api/v2/edan/localidades-estado
- `GET, PUT, DELETE` /api/v2/edan/localidades-estado/{id}
- `POST` /api/v2/edan/localidades/cabecera
- `POST` /api/v2/edan/localidades/documento
- `PUT` /api/v2/edan/localidades/estado
- `GET` /api/v2/edan/localidades/filtrar
- `POST` /api/v2/edan/localidades/foto/subir
- `GET` /api/v2/edan/localidades/mis-estados
- `GET` /api/v2/edan/localidades/mis-reportes
- `GET` /api/v2/edan/localidades/mis-resumen
- `GET` /api/v2/edan/localidades/municipio/{id_municipio}
- `GET` /api/v2/edan/localidades/municipio/{id_municipio}/resumen
- `GET` /api/v2/edan/localidades/por-id-local/{id_local}
- `GET` /api/v2/edan/localidades/{id_localidad}
- `GET, POST, DELETE` /api/v2/edan/localidades/{id_localidad}/danos-agricultura
- `POST` /api/v2/edan/localidades/{id_localidad}/danos-agricultura/con-foto
- `DELETE` /api/v2/edan/localidades/{id_localidad}/danos-agricultura/seccion/{id_seccion}
- `GET, POST, DELETE` /api/v2/edan/localidades/{id_localidad}/danos-infra-publica
- `POST` /api/v2/edan/localidades/{id_localidad}/danos-infra-publica/con-foto
- `DELETE` /api/v2/edan/localidades/{id_localidad}/danos-infra-publica/seccion/{id_seccion}
- `GET, POST, DELETE` /api/v2/edan/localidades/{id_localidad}/danos-pecuarios
- `POST` /api/v2/edan/localidades/{id_localidad}/danos-pecuarios/con-foto
- `DELETE` /api/v2/edan/localidades/{id_localidad}/danos-pecuarios/seccion/{id_seccion}
- `GET, POST, DELETE` /api/v2/edan/localidades/{id_localidad}/danos-viales
- `POST` /api/v2/edan/localidades/{id_localidad}/danos-viales/con-foto
- `DELETE` /api/v2/edan/localidades/{id_localidad}/danos-viales/seccion/{id_seccion}
- `GET, POST, DELETE` /api/v2/edan/localidades/{id_localidad}/danos-vivienda
- `POST` /api/v2/edan/localidades/{id_localidad}/danos-vivienda/con-foto
- `DELETE` /api/v2/edan/localidades/{id_localidad}/danos-vivienda/seccion/{id_seccion}
- `PUT` /api/v2/edan/localidades/{id_localidad}/desconsolidar
- `GET, PUT, DELETE` /api/v2/edan/localidades/{id_localidad}/documento
- `PUT` /api/v2/edan/localidades/{id_localidad}/estado
- `GET, POST, DELETE` /api/v2/edan/localidades/{id_localidad}/impacto-poblacion
- `DELETE` /api/v2/edan/localidades/{id_localidad}/impacto-poblacion/seccion/{id_seccion}
- `GET, POST, DELETE` /api/v2/edan/localidades/{id_localidad}/infra-productiva
- `POST` /api/v2/edan/localidades/{id_localidad}/infra-productiva/con-foto
- `DELETE` /api/v2/edan/localidades/{id_localidad}/infra-productiva/seccion/{id_seccion}
- `GET, POST, DELETE` /api/v2/edan/localidades/{id_localidad}/necesidad-humanitaria
- `GET, POST, DELETE` /api/v2/edan/localidades/{id_localidad}/necesidad-salud
- `GET, POST, DELETE` /api/v2/edan/localidades/{id_localidad}/primera-respuesta
- `GET, POST, DELETE` /api/v2/edan/localidades/{id_localidad}/proteccion
- `DELETE` /api/v2/edan/localidades/{id_localidad}/proteccion/seccion/{id_seccion}
- `GET, POST, DELETE` /api/v2/edan/localidades/{id_localidad}/salud-establecimientos
- `POST` /api/v2/edan/localidades/{id_localidad}/salud-establecimientos/con-foto
- `DELETE` /api/v2/edan/localidades/{id_localidad}/salud-establecimientos/seccion/{id_seccion}
- `GET, POST, DELETE` /api/v2/edan/localidades/{id_localidad}/servicios-basicos
- `POST` /api/v2/edan/localidades/{id_localidad}/servicios-basicos/con-foto
- `DELETE` /api/v2/edan/localidades/{id_localidad}/servicios-basicos/seccion/{id_seccion}
- `GET, POST, DELETE` /api/v2/edan/localidades/{id_localidad}/unidades-educativas
- `POST` /api/v2/edan/localidades/{id_localidad}/unidades-educativas/con-foto
- `DELETE` /api/v2/edan/localidades/{id_localidad}/unidades-educativas/seccion/{id_seccion}
- `GET` /api/v2/edan/mis-estados
- `GET` /api/v2/edan/mis-reportes
- `GET` /api/v2/edan/mis-resumen
- `GET` /api/v2/edan/reportes/agricultura
- `GET` /api/v2/edan/reportes/geografico
- `GET` /api/v2/edan/reportes/mis-reportes
- `GET` /api/v2/edan/reportes/pecuario
- `GET` /api/v2/edan/reportes/resumen
- `GET` /api/v2/edan/resumen/edan/contadores
- `GET` /api/v2/edan/resumen/edan/graficas
- `GET` /api/v2/edan/resumen/formularios/contadores
- `GET` /api/v2/edan/resumen/formularios/graficas
- `POST` /api/v2/edan/sync/ack
- `GET` /api/v2/edan/sync/pull
- `POST` /api/v2/edan/sync/push
- `GET, POST` /api/v2/edan/tipo-evento
- `GET, PUT, DELETE` /api/v2/edan/tipo-evento/{id}
- `GET, POST` /api/v2/edan/tipo-localidad
- `GET, PUT, DELETE` /api/v2/edan/tipo-localidad/{id}
- `PUT, DELETE` /api/v2/edan/{id}
- `GET` /api/v2/edan/{id}/aprobacion
- `PUT` /api/v2/edan/{id}/aprobacion/alcalde
- `PUT` /api/v2/edan/{id}/aprobacion/dgr
- `PUT` /api/v2/edan/{id}/aprobacion/ugr
- `PUT` /api/v2/edan/{id}/aprobacion/videcid
- `GET` /api/v2/edan/{ref}
- `PUT` /api/v2/edan/{ref}/deshacer

## `api/v2/firma-digital`

- `POST` /api/v2/firma-digital/documento/{id_documento}/validar
- `POST` /api/v2/firma-digital/validar-pdf
- `POST` /api/v2/firma-digital/validar-pdf-url

## `api/v2/motor-ia`

- `GET, POST` /api/v2/motor-ia/busqueda
- `POST` /api/v2/motor-ia/chat
- `POST, GET` /api/v2/motor-ia/documentos
- `GET, PUT, DELETE` /api/v2/motor-ia/documentos/{documento_id}
- `GET` /api/v2/motor-ia/documentos/{documento_id}/chunks
- `GET, HEAD` /api/v2/motor-ia/documentos/{documento_id}/descargar
- `POST` /api/v2/motor-ia/documentos/{documento_id}/verificar
- `GET, POST` /api/v2/motor-ia/grupos
- `GET, PUT, DELETE` /api/v2/motor-ia/grupos/{grupo_id}
- `GET` /api/v2/motor-ia/grupos/{grupo_id}/documentos
- `GET` /api/v2/motor-ia/health
- `GET, POST` /api/v2/motor-ia/llm/modo
- `GET, POST` /api/v2/motor-ia/llm/proveedores
- `GET, PUT, DELETE` /api/v2/motor-ia/llm/proveedores/{proveedor_id}
- `POST` /api/v2/motor-ia/llm/proveedores/{proveedor_id}/probar
- `GET` /api/v2/motor-ia/llm/uso/resumen
- `GET, POST` /api/v2/motor-ia/tipos-documento
- `PUT, DELETE` /api/v2/motor-ia/tipos-documento/{tipo_id}
- `POST` /api/v2/motor-ia/verificacion/general
- `POST` /api/v2/motor-ia/voz

## `api/v2/ndvi`

- `GET` /api/v2/ndvi/alertas
- `GET` /api/v2/ndvi/comunidad
- `GET` /api/v2/ndvi/comunidad/{codigo_comunidad}/evolucion
- `GET` /api/v2/ndvi/comunidad/{codigo_comunidad}/serie
- `GET` /api/v2/ndvi/escenas
- `GET` /api/v2/ndvi/escenas/consultar
- `GET` /api/v2/ndvi/estadisticas/resumen
- `GET` /api/v2/ndvi/geojson/bbox
- `GET` /api/v2/ndvi/geojson/mapa-calor
- `POST` /api/v2/ndvi/ingestar
- `GET` /api/v2/ndvi/procesamiento/log

## `api/v2/repositorio`

- `GET` /api/v2/repositorio/documentos/buscar
- `GET` /api/v2/repositorio/documentos/filtrar
- `GET, PUT, DELETE` /api/v2/repositorio/documentos/{id_documento}
- `GET` /api/v2/repositorio/documentos/{id_documento}/descargar
- `DELETE` /api/v2/repositorio/documentos/{id_documento}/hard
- `POST, GET` /api/v2/repositorio/edan/{id_edan}/documentos
- `POST, GET` /api/v2/repositorio/rida/eventos/{id_evento_rida}/documentos
- `GET, POST` /api/v2/repositorio/tipos
- `GET, PUT, DELETE` /api/v2/repositorio/tipos/{id_tipo}

## `api/v2/rida`

- `GET` /api/v2/rida/edan-aprobados
- `GET` /api/v2/rida/empadronamiento/cat-estado-formulario
- `GET` /api/v2/rida/empadronamiento/cat-parentesco
- `GET` /api/v2/rida/empadronamiento/cat-tipo-albergue
- `GET` /api/v2/rida/empadronamiento/cat-tipo-discapacidad
- `GET, PUT, DELETE` /api/v2/rida/empadronamiento/familias/{id_familia}
- `GET, POST` /api/v2/rida/empadronamiento/familias/{id_familia}/integrantes
- `GET, POST` /api/v2/rida/empadronamiento/familias/{id_familia}/ubicaciones
- `GET, POST` /api/v2/rida/empadronamiento/formularios
- `GET` /api/v2/rida/empadronamiento/formularios/mis
- `GET, PUT, DELETE` /api/v2/rida/empadronamiento/formularios/{id_formulario}
- `GET, POST` /api/v2/rida/empadronamiento/formularios/{id_formulario}/familias
- `GET, PUT, DELETE` /api/v2/rida/empadronamiento/integrantes/{id_integrante}
- `GET` /api/v2/rida/empadronamiento/personas/buscar
- `POST` /api/v2/rida/empadronamiento/sync
- `GET, PUT, DELETE` /api/v2/rida/empadronamiento/ubicaciones/{id_ubicacion}
- `GET` /api/v2/rida/evento/cat-estado-evento
- `GET` /api/v2/rida/evento/integrantes
- `GET` /api/v2/rida/evento/reporte
- `POST` /api/v2/rida/evento/{id_edan}/habilitar
- `GET` /api/v2/rida/evento/{id_evento_rida}
- `POST` /api/v2/rida/evento/{id_evento_rida}/atender
- `POST` /api/v2/rida/evento/{id_evento_rida}/cerrar
- `POST` /api/v2/rida/evento/{id_evento_rida}/deshabilitar
- `GET` /api/v2/rida/evento/{id_evento_rida}/localidades
- `GET` /api/v2/rida/evento/{identificador}/integrantes
- `GET` /api/v2/rida/evento/{identificador}/reporte
- `GET` /api/v2/rida/eventos
- `GET, POST` /api/v2/rida/necesidades/cat-articulos
- `GET, PUT, DELETE` /api/v2/rida/necesidades/cat-articulos/{id_articulo}
- `GET, POST` /api/v2/rida/necesidades/cat-categorias
- `GET, PUT, DELETE` /api/v2/rida/necesidades/cat-categorias/{id_categoria}
- `GET, POST` /api/v2/rida/necesidades/cat-insumos-rehabilitacion
- `GET, PUT, DELETE` /api/v2/rida/necesidades/cat-insumos-rehabilitacion/{id_insumo}
- `GET, POST` /api/v2/rida/necesidades/cat-tipos-rehabilitacion
- `GET, PUT, DELETE` /api/v2/rida/necesidades/cat-tipos-rehabilitacion/{id_tipo}
- `GET, POST` /api/v2/rida/necesidades/cat-unidades-medida
- `GET, PUT, DELETE` /api/v2/rida/necesidades/cat-unidades-medida/{id_unidad}
- `GET, POST` /api/v2/rida/necesidades/familias/{id_familia}/necesidades
- `GET, POST` /api/v2/rida/necesidades/formularios/{id_formulario}/necesidades
- `GET, PUT, DELETE` /api/v2/rida/necesidades/necesidades/{id_necesidad}
- `POST` /api/v2/rida/necesidades/sync
- `POST, GET` /api/v2/rida/solicitudes
- `GET` /api/v2/rida/solicitudes/cat-cadena-aprobacion
- `PUT` /api/v2/rida/solicitudes/cat-cadena-aprobacion/{id_modalidad}
- `GET` /api/v2/rida/solicitudes/cat-etapas
- `GET` /api/v2/rida/solicitudes/cat-modalidades
- `GET` /api/v2/rida/solicitudes/cat-requisitos
- `GET, PUT, DELETE` /api/v2/rida/solicitudes/{id_solicitud}
- `GET` /api/v2/rida/solicitudes/{id_solicitud}/aprobacion
- `PUT` /api/v2/rida/solicitudes/{id_solicitud}/aprobacion/{nivel}
- `GET` /api/v2/rida/solicitudes/{id_solicitud}/bitacora
- `GET` /api/v2/rida/solicitudes/{id_solicitud}/checklist
- `POST, GET` /api/v2/rida/solicitudes/{id_solicitud}/documentos
- `DELETE` /api/v2/rida/solicitudes/{id_solicitud}/documentos/{id_solicitud_documento}
- `POST` /api/v2/rida/solicitudes/{id_solicitud}/rechazar

## `api/v2/shared`

- `GET` /api/v2/shared/censo/poblacion/departamento/{id}
- `GET` /api/v2/shared/censo/poblacion/departamentos
- `GET` /api/v2/shared/censo/poblacion/municipio/{id}
- `GET` /api/v2/shared/censo/poblacion/municipios
- `GET` /api/v2/shared/censo/poblacion/nacional
- `GET` /api/v2/shared/censo/poblacion/provincia/{id}
- `GET` /api/v2/shared/censo/poblacion/provincias
- `GET, POST` /api/v2/shared/comunidades
- `GET` /api/v2/shared/comunidades/geojson
- `GET, PUT, DELETE` /api/v2/shared/comunidades/{codigo_ine}
- `GET` /api/v2/shared/comunidades/{codigo_ine}/geojson
- `GET` /api/v2/shared/comunidades/{codigo_ine}/poblacion
- `GET, POST` /api/v2/shared/cultivos
- `GET` /api/v2/shared/cultivos/grupos
- `GET, PUT, DELETE` /api/v2/shared/cultivos/{id}
- `GET, POST` /api/v2/shared/departamentos
- `GET, PUT, DELETE` /api/v2/shared/departamentos/{id}
- `GET, POST` /api/v2/shared/manzanos
- `GET` /api/v2/shared/manzanos/geojson
- `GET, PUT, DELETE` /api/v2/shared/manzanos/{codigo_ine}
- `GET` /api/v2/shared/manzanos/{codigo_ine}/geojson
- `GET` /api/v2/shared/manzanos/{codigo_ine}/poblacion
- `GET, POST` /api/v2/shared/municipios
- `GET` /api/v2/shared/municipios/geojson
- `GET` /api/v2/shared/municipios/geom
- `GET` /api/v2/shared/municipios/ubicacion
- `GET, PUT, DELETE` /api/v2/shared/municipios/{id}
- `GET` /api/v2/shared/municipios/{id}/geojson
- `GET` /api/v2/shared/municipios/{id}/geom
- `GET, POST` /api/v2/shared/pecuario
- `GET` /api/v2/shared/pecuario/grupos
- `GET, PUT, DELETE` /api/v2/shared/pecuario/{id}
- `GET, POST` /api/v2/shared/provincias
- `GET, PUT, DELETE` /api/v2/shared/provincias/{id}

## `api/v2/sinb`

- `GET, POST` /api/v2/sinb/avisos
- `GET, PUT, DELETE` /api/v2/sinb/avisos/{id}
- `GET, POST` /api/v2/sinb/caracteristica
- `GET, PUT, DELETE` /api/v2/sinb/caracteristica/{id}
- `GET` /api/v2/sinb/catalogo/borrados
- `GET, POST` /api/v2/sinb/categoria-pronostico
- `GET, PUT, DELETE` /api/v2/sinb/categoria-pronostico/{id}
- `GET, POST` /api/v2/sinb/comportamiento
- `GET, PUT, DELETE` /api/v2/sinb/comportamiento/{id}
- `GET, POST` /api/v2/sinb/escenario
- `GET, PUT, DELETE` /api/v2/sinb/escenario/{id}
- `GET, POST` /api/v2/sinb/grupo
- `GET, PUT, DELETE` /api/v2/sinb/grupo/{id}
- `GET, POST` /api/v2/sinb/indicador-natural
- `GET, PUT, DELETE` /api/v2/sinb/indicador-natural/{id}
- `GET, POST` /api/v2/sinb/indicador-natural/{id}/fotos
- `PUT, DELETE` /api/v2/sinb/indicador-natural/{id}/fotos/{id_foto}
- `GET` /api/v2/sinb/mapa/comunidades/geojson
- `GET` /api/v2/sinb/mapa/manzanos/geojson
- `GET` /api/v2/sinb/mapa/municipios/geojson
- `GET` /api/v2/sinb/mapa/pronosticos/geojson
- `GET, POST` /api/v2/sinb/observador-indice
- `GET, PUT, DELETE` /api/v2/sinb/observador-indice/{id}
- `GET` /api/v2/sinb/observadores/ranking
- `GET` /api/v2/sinb/pronostico-comunidad
- `GET` /api/v2/sinb/pronostico-comunidad/{codigo_ine}
- `GET, POST` /api/v2/sinb/pronostico-corto
- `GET, PUT, DELETE` /api/v2/sinb/pronostico-corto/{id}
- `GET` /api/v2/sinb/pronostico-diario/historico
- `POST` /api/v2/sinb/pronostico-digital/actualizar-municipio/{id_municipio}
- `GET` /api/v2/sinb/pronostico-digital/consultar
- `GET` /api/v2/sinb/pronostico-digital/diario
- `GET` /api/v2/sinb/pronostico-digital/diario/{id_municipio}
- `GET` /api/v2/sinb/pronostico-digital/hourly/{lat}/{lon}
- `GET` /api/v2/sinb/pronostico-digital/mapa
- `GET, POST` /api/v2/sinb/pronostico-largo
- `GET, PUT, DELETE` /api/v2/sinb/pronostico-largo/{id}
- `POST` /api/v2/sinb/pronostico-largo/{id}/item/{id_item}/escenario
- `PUT, DELETE` /api/v2/sinb/pronostico-largo/{id}/item/{id_item}/escenario/{id_escenario}
- `DELETE` /api/v2/sinb/pronostico/{id}/observador/{id_usuario}
- `POST, GET` /api/v2/sinb/pronostico/{id}/observadores
- `GET` /api/v2/sinb/reporte/pronosticos
- `GET, POST` /api/v2/sinb/significado
- `GET, PUT, DELETE` /api/v2/sinb/significado/{id}
- `POST` /api/v2/sinb/verificacion/calcular
- `GET` /api/v2/sinb/verificacion/pendientes
- `PUT` /api/v2/sinb/verificacion/{id_pronostico}
- `GET, POST` /api/v2/sinb/zona-geografica
- `GET, PUT, DELETE` /api/v2/sinb/zona-geografica/{id}

## `api/v2/upload`

- `POST` /api/v2/upload
- `GET` /api/v2/upload/descargar/{path}

## `api/v2/usuarios`

- `GET, POST` /api/v2/usuarios/
- `GET, POST` /api/v2/usuarios/acciones
- `GET, PUT, DELETE` /api/v2/usuarios/acciones/{id}
- `GET, POST` /api/v2/usuarios/aplicaciones
- `GET, PUT, DELETE` /api/v2/usuarios/aplicaciones/{id}
- `GET` /api/v2/usuarios/auditoria
- `POST` /api/v2/usuarios/importar
- `GET` /api/v2/usuarios/permisos
- `GET` /api/v2/usuarios/permisos/estructura
- `GET` /api/v2/usuarios/permisos/rol/{id_rol}
- `POST, DELETE` /api/v2/usuarios/permisos/{id_rol}/{id_aplicacion}/{id_accion}
- `GET, POST` /api/v2/usuarios/roles
- `PUT` /api/v2/usuarios/roles/{id_rol}/permisos
- `GET, PUT, DELETE` /api/v2/usuarios/roles/{id}
- `GET` /api/v2/usuarios/sesiones
- `GET, PUT, DELETE` /api/v2/usuarios/{id}
- `PUT` /api/v2/usuarios/{id}/cuenta

