#!/usr/bin/env bash
# ================================================================
#  instalar_skill.sh — enlaza el skill `sinagersat-release` (que vive en
#  este repositorio) en el directorio de skills de OpenCode del proyecto.
#  Hace falta tras clonar/mover el despliegue, porque .opencode/ queda
#  fuera de este repo.
#
#  Uso:  bash instalar_skill.sh [directorio_del_proyecto]   (por defecto /proyectos)
# ================================================================
set -euo pipefail
BASE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="$BASE/opencode/skills/sinagersat-release"
PROY="${1:-/proyectos}"
DST="$PROY/.opencode/skills"

[ -f "$SRC/SKILL.md" ] || { echo "[!] falta $SRC/SKILL.md"; exit 1; }
mkdir -p "$DST"
REL=$(realpath --relative-to="$DST" "$SRC")
ln -sfn "$REL" "$DST/sinagersat-release"

echo "  skill     : $SRC"
echo "  enlace    : $DST/sinagersat-release -> $REL"
if head -2 "$DST/sinagersat-release/SKILL.md" | grep -q "name:"; then
    echo "  [OK] se lee SKILL.md a través del enlace"
else
    echo "  [!] el enlace no resuelve; probá con la ruta absoluta:"
    echo "      ln -sfn $SRC $DST/sinagersat-release"
    exit 1
fi
echo
echo "  En OpenCode:  /reload   y luego  @sinagersat-release ¿qué versión está desplegada?"
