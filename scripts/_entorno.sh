#!/bin/bash
# ================================================================
#  _entorno.sh — include común de los scripts de arranque.
#  Deja definida BASE, REPO, VENV y todas las variables de sizing.conf
#  respetando este orden de prioridad (el primero gana):
#
#     1. variables exportadas (entorno / docker run -e)
#     2. /<REPO>/.env               (secretos y modo del proyecto)
#     3. <BASE>/sizing.conf         (ajuste de workers/RAM/puertos)
#     4. defaults de run_*.sh
#
#  Uso en los scripts:   . "$(dirname "${BASH_SOURCE[0]}")/_entorno.sh"
# ================================================================

BASE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SIZING="$BASE/sizing.conf"

# --- 1ª pasada: leer solo las RUTAS desde sizing.conf (en subshell, sin
#     contaminar el entorno) para saber dónde está el .env --------------
_SIZING_REPO=$( . "$SIZING" >/dev/null 2>&1; echo "${SINAGERSAT_REPO_DIR:-}" )
REPO="${SINAGERSAT_REPO_DIR:-${_SIZING_REPO:-/proyectos/SINAGERSAT}}"
unset _SIZING_REPO

# --- 2ª pasada: cargar los secretos del proyecto ----------------------
# Cargamos a mano (no `set -a; . .env`) para que una variable YA definida en
# el entorno gane sobre el .env, igual que hace python-dotenv en la API:
#     entorno (docker run -e)  >  .env  >  sizing.conf  >  default del script
if [ -f "$REPO/.env" ]; then
    while IFS= read -r line || [ -n "$line" ]; do
        case "$line" in
            ''|\#*|export\ *) continue ;;
        esac
        case "$line" in
            *\=*) ;;
            *) continue ;;
        esac
        key=${line%%=*}
        val=${line#*=}
        # sin espacios alrededor del '=' ni comillas envolventes
        key=$(printf '%s' "$key" | tr -d '[:space:]')
        [ -z "$key" ] && continue
        case "$val" in
            \"*\") val=${val#\"}; val=${val%\"} ;;
            \'*\') val=${val#\'}; val=${val%\'} ;;
        esac
        if [ -z "${!key:-}" ]; then
            export "$key=$val"
        fi
    done < "$REPO/.env"
fi

# --- 3ª pasada: sizing.conf, pero sin pisar nada ya definido ----------
[ -f "$SIZING" ] && . "$SIZING"

# Si .env redefinió la ruta del repo, se respetan todas las rutas derivadas.
REPO="${SINAGERSAT_REPO_DIR:-$REPO}"
VENV="${SINAGERSAT_VENV:-$REPO/venv}"
export SINAGERSAT_REPO_DIR="$REPO" SINAGERSAT_VENV="$VENV"
