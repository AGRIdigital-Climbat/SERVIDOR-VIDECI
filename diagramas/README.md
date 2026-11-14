# Diagramas de la base de datos — `db_sinagersat`

Generados **desde la BD en vivo** (PostgreSQL 16) el 2026-11-11.

| Dato | Valor |
|---|---|
| Esquemas | 9 |
| Tablas | 143 |
| Claves foráneas | 253 |

## Contenido

| Archivo | Qué es |
|---|---|
| `index.html` | **Visor interactivo**: pestañas por esquema, diagrama Mermaid con zoom |
| `esquemas.svg` / `.png` | Mapa general: relaciones entre esquemas con conteo de FK |
| `er_<esquema>.svg` / `.png` | Diagrama ER de cada esquema (Graphviz, listo para abrir) |
| `er_<esquema>.mmd` | Código Mermaid (pegar en mermaid.live, VS Code, GitHub) |
| `er_<esquema>.md` | Diagrama + listado de tablas en Markdown |
| `diccionario_<esquema>.md` | Diccionario completo: todas las columnas, tipos, nulos, default, PK/FK |
| `generar_diagramas.py` | Script que regenera todo |

Los nodos muestran **solo PK y FK** (más el conteo de columnas restantes) para que
sean legibles. El detalle completo de cada tabla está en `diccionario_<esquema>.md`.
Las tablas de otros esquemas aparecen en gris y con borde discontinuo.

## Cómo verlos

### Opción 1 — por el proxy Nginx (ya está corriendo)

Los diagramas se sirven bajo el mismo puerto que la API:

```
http://<IP-DEL-HOST>:8080/diagramas/index.html
http://<IP-DEL-HOST>:8080/diagramas/esquemas.svg
```

Dentro del contenedor:

```
http://127.0.0.1:8080/diagramas/
```

### Opción 2 — copiar los archivos al host

Desde el host (fuera del contenedor):

```bash
docker cp <contenedor>:/proyectos/despliegue_sinagersat/diagramas ./diagramas
```

y abre `./diagramas/index.html` en el navegador (necesita internet para cargar
Mermaid desde CDN; los `.svg` y `.png` no necesitan nada).

### Opción 3 — sin sacar archivos del contenedor

```bash
docker exec <contenedor> cat /proyectos/despliegue_sinagersat/diagramas/esquemas.svg > esquemas.svg
```

O copia el contenido de un `.mmd` y pégalo en <https://mermaid.live>.

## Regenerar tras cambios en la BD

```bash
cd /proyectos/despliegue_sinagersat/diagramas
/proyectos/SINAGERSAT/venv/bin/python generar_diagramas.py
for f in *.dot; do dot -Tpng -Gdpi=140 "$f" -o "${f%.dot}.png"; done
```

Requiere `graphviz` (`apt-get install -y graphviz`).

## Servidor (reiniciar si se cae)

Los diagramas los sirve **Nginx** bajo Supervisor, en el mismo puerto que la API:

```bash
supervisorctl restart sinagersat:sinagersat-proxy
curl -s -o /dev/null -w '%{http_code}\n' http://127.0.0.1:8080/diagramas/
```

Config: `/etc/nginx/sites-available/sinagersat` (`/diagramas/` → este directorio).
No hay que arrancar ningún `http.server` aparte.

> Nota: los diagramas quedan expuestos sin autenticación en el puerto público.
> Si no quieres publicarlos, comenta el bloque `location /diagramas/` y recarga Nginx.

## Esquemas incluidos

| Esquema | Tablas | FK |
|---|---|---|
| `rida` | 58 | 114 |
| `edan` | 28 | 55 |
| `sinb` | 28 | 51 |
| `motor_ia` | 8 | 5 |
| `usuarios` | 7 | 10 |
| `shared` | 7 | 2 |
| `rea` | 4 | 9 |
| `repositorio` | 2 | 7 |
| `public` | 1 | 0 |
