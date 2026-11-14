#!/bin/bash
# ================================================================
#  SINAGERSAT - COPIAR Y VALIDAR DUMP EN despliegue/dump/
#  Uso: bash scripts/30_copiar_dump.sh [ruta_opcional.sql]
# ================================================================
set -e
DEST="/proyectos/SINAGERSAT/despliegue/dump"

if [ -n "$1" ]; then
    DUMP="$1"
else
    DUMP=$(ls -1t /proyectos/db_sinagersat_*.sql 2>/dev/null | head -1)
fi

[ -n "$DUMP" ] && [ -s "$DUMP" ] || {
    echo "  [ERROR] No hay dump en /proyectos/db_sinagersat_*.sql"
    echo "          Copia el archivo y reintenta, o pasa la ruta como argumento."
    exit 1
}

SIZE=$(du -h "$DUMP" | cut -f1)
echo "  Dump: $DUMP ($SIZE)"

# Validaciones básicas
head -c 2000 "$DUMP" | grep -qE "PostgreSQL database dump|CREATE (DATABASE|SCHEMA|EXTENSION)" \
    && echo "  [OK] Cabecera de dump PostgreSQL reconocida" \
    || echo "  [!] No se reconoce cabecera típica de pg_dump (revisar)"

grep -q "CREATE EXTENSION IF NOT EXISTS postgis" "$DUMP" \
    && echo "  [OK] Incluye PostGIS" \
    || echo "  [!] No incluye 'CREATE EXTENSION ... postgis'"

grep -q "CREATE EXTENSION IF NOT EXISTS vector" "$DUMP" \
    && echo "  [OK] Incluye pgvector" \
    || echo "  [!] No incluye 'CREATE EXTENSION ... vector'"

mkdir -p "$DEST"
cp -f "$DUMP" "$DEST/"
echo "  [OK] Copiado a $DEST/$(basename "$DUMP")"
ls -lh "$DEST"
