# PRUEBA DE PERSISTENCIA — dato de prueba creado por el agente OpenCode

> ⚠️ ESTOS DOS REGISTROS **NO SON INFORMACIÓN OFICIAL**. Son datos ficticios creados el
> 2026-11-14T12:30:02-05:00 para comprobar que lo escrito por API sobrevive a un reinicio del servidor.

| Campo | Valor |
|---|---|
| Token de la prueba | `9773f8f0` |
| Creados por | usuario `7051296` (id_usuario **30**, rol 7 Responsable Local) |
| Método | `POST /api/v1/edan/localidades` → **HTTP 201** (JWT real, no SQL directo) |
| Registros | `edan.edan_localidades` **id 343714** y **id 343715** |
| Nombres | `PRUEBA-OPENCODE-9773f8f0-01` / `PRUEBA-OPENCODE-9773f8f0-02` (columna `localidad`) |
| Municipio | 70101 Santa Cruz de la Sierra (depts 7 / prov 701) |
| Poblaciones | 1101 y 1102 (valores imposibles a propósito, para identificarlos) |

## Línea base tomada ANTES del reinicio

| Métrica | Valor |
|---|---|
| edan.edan | 6 |
| edan.edan_localidades | 143 (141 reales + 2 de prueba) |
| shared.municipio | 343 |
| Contenedor | 1a77c08855ab |
| Uptime contenedor | 1192 min |
| RAM cgroup | 1.98 GiB |
| oom_kill | 0 |
| Disco /proyectos | 96% usados, 1.8G libres |
| git HEAD | 5635888 |
| sha256 sizing.conf | 3c87390a43bc1e83 |
| /etc/supervisor conf | aa608494fac3ee0f |

## Cómo verificar después de levantar

```bash
bash /proyectos/despliegue_sinagersat/pruebas/persistencia/verificar.sh
# o con la contraseña en la variable de entorno:
PASS='la-contrasena' bash /proyectos/despliegue_sinagersat/pruebas/persistencia/verificar.sh
```

## Qué se espera

- **Sobrevive** (`docker restart`): BD (volumen), /proyectos (bind del host), /root/.opencode,
  y también /etc y /tmp porque el contenedor no se destruye.
- **Se pierde solo si se RECReA el contenedor desde la imagen**: /etc y /tmp → los datos de la BD
  y del despliegue igual tienen que estar; la config de Supervisor/Nginx se recupera con
  `bash /proyectos/despliegue_sinagersat/scripts/instalar_config.sh`.

## Limpieza (cuando terminemos de comprobar)

```bash
# por API, con el mismo usuario (borrado físico de la localidad huérfana)
curl -X DELETE -H "Authorization: Bearer <TOKEN>" \
  http://127.0.0.1:8080/api/v1/edan/localidades/343714
curl -X DELETE -H "Authorization: Bearer <TOKEN>" \
  http://127.0.0.1:8080/api/v1/edan/localidades/343715
```
