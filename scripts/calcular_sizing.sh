#!/bin/bash
# ================================================================
#  calcular_sizing.sh — propone el nº de workers según RAM y vCPU.
#  Se usa AL CLONAR el despliegue a otro servidor, o para simular
#  cuánto se puede subir sin mover nada.
#
#  Uso:
#     bash calcular_sizing.sh                    # informa (servidor actual)
#     bash calcular_sizing.sh --sim 8 4          # simula 8 GiB / 4 vCPU
#     bash calcular_sizing.sh --apply            # reescribe sizing.conf
#     bash calcular_sizing.sh --apply --force    # sin preguntar
#
#  Reglas (calibradas midiendo ESTE despliegue, 2 GiB / 4 vCPU):
#     worker API          = 0.20 GiB   (RSS real 165-182 MB en reposo)
#     worker embeddings   = 0.70 GiB   (RSS real 663 MB: modelo ONNX en RAM)
#     PostgreSQL          = 0.40 GiB   (shared_buffers + backends)
#     nginx + misc        = 0.15 GiB
#     margen de seguridad = 10 % de la RAM
#     tope API            = nº de vCPU (más workers que CPUs no aporta)
#     tope embeddings     = 3, y nunca más workers que vCPU
# ================================================================
set -e
BASE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SIZING="$BASE/sizing.conf"

# ---------- 0. argumentos ----------
SIM_GiB=""; SIM_CPU=""; APPLY=0; FORCE=0
while [ $# -gt 0 ]; do
    case "$1" in
        --sim)
            SIM_GiB="${2:-}"; SIM_CPU="${3:-}"
            if   [ $# -ge 3 ]; then shift 3
            elif [ $# -ge 2 ]; then shift 2
            else shift 1
            fi ;;
        --apply) APPLY=1 ;;
        --force) FORCE=1 ;;
        *) : ;;
    esac
done

# ---------- 1. RAM disponible para el contenedor ----------
MEM_BYTES=""
# cgroup v2: es el límite REAL del contenedor (lo que manda), no lo que ve /proc/meminfo
if [ -r /sys/fs/cgroup/memory.max ]; then
    v=$(cat /sys/fs/cgroup/memory.max 2>/dev/null || echo "")
    [ -n "$v" ] && [ "$v" != "max" ] && MEM_BYTES="$v"
fi
# cgroup v1
if [ -z "$MEM_BYTES" ] && [ -r /sys/fs/cgroup/memory/memory.limit_in_bytes ]; then
    v=$(cat /sys/fs/cgroup/memory/memory.limit_in_bytes)
    [ "$v" -lt 1099511627776 ] && MEM_BYTES="$v"   # 1 TiB ≈ "sin límite"
fi
if [ -z "$MEM_BYTES" ]; then
    MEM_KB=$(awk '/MemTotal/{print $2}' /proc/meminfo)
    MEM_BYTES=$((MEM_KB * 1024))
    ORIGEN="/proc/meminfo (el contenedor no tiene límite de cgroup)"
else
    ORIGEN="cgroup (límite del contenedor)"
fi
MEM_GiB=$(awk -v b="$MEM_BYTES" 'BEGIN{printf "%.2f", b/1073741824}')

# ---------- 2. vCPU ----------
NPROC=$(nproc)

# ---------- 3. simulación ----------
if [ -n "$SIM_GiB" ]; then
    MEM_GiB="$SIM_GiB"; ORIGEN="SIMULADO (--sim)"
    [ -n "$SIM_CPU" ] && NPROC="$SIM_CPU"
fi

# ---------- 4. workers ----------
EMB=$(awk -v g="$MEM_GiB" 'BEGIN{ if (g>=14) print 3; else if (g>=6) print 2; else print 1 }')
[ "$EMB" -gt "$NPROC" ] && EMB=$NPROC

USABLE=$(awk -v g="$MEM_GiB" 'BEGIN{printf "%.2f", g*0.90}')
FIXED=$(awk -v e="$EMB" 'BEGIN{printf "%.2f", 0.40 + 0.15 + e*0.70}')
FREE=$(awk -v u="$USABLE" -v f="$FIXED" 'BEGIN{printf "%.2f", u-f}')
API=$(awk -v f="$FREE" 'BEGIN{ w=int(f/0.20); if (w<1) w=1; print w }')
[ "$API" -gt "$NPROC" ] && API=$NPROC
LIMIT_CONC=$((API * 200))
ESTIMADA=$(awk -v a="$API" -v e="$EMB" 'BEGIN{printf "%.2f", 0.40+0.15+e*0.70+a*0.20}')

# ---------- 5. salida ----------
echo "=================================================="
echo "  SINAGERSAT — dimensionamiento"
echo "=================================================="
printf "  %-28s %s GiB  (%s)\n" "RAM del contenedor:" "$MEM_GiB" "$ORIGEN"
printf "  %-28s %s vCPU\n" "CPU:" "$NPROC"
echo   "--------------------------------------------------"
printf "  %-28s %s\n" "Fijo (PG 0.40 + nginx/misc 0.15):" "0.55 GiB"
printf "  %-28s %s   (%s x 0.70 GiB)\n" "Workers de embeddings:" "$EMB" "$EMB"
printf "  %-28s %s GiB\n" "RAM utilizable (90%):" "$USABLE"
printf "  %-28s %s GiB\n" "Libre para la API:" "$FREE"
printf "  %-28s %s   (x 0.20 GiB, tope = vCPU)\n" "Workers de la API:" "$API"
echo   "--------------------------------------------------"
printf "  %-28s %s GiB\n" "RAM estimada con esto:" "$ESTIMADA"
echo   "  Referencia medida: API=2/EMB=1 en 2 GiB -> pico 1.90 GiB, sin OOM"
echo   "--------------------------------------------------"
echo "  Valores:"
echo "     SINAGERSAT_API_WORKERS=$API"
echo "     SINAGERSAT_EMBEDDINGS_WORKERS=$EMB"
echo "     SINAGERSAT_API_LIMIT_CONCURRENCY=$LIMIT_CONC"

if [ "$APPLY" != "1" ]; then
    echo
    echo "  Sin cambios. Usa --apply para reescribir $SIZING"
    echo "  (o --sim <GiB> <vCPU> para simular otro servidor, p. ej. --sim 8 4)"
    exit 0
fi

if [ "$FORCE" != "1" ]; then
    printf "\n¿Sobrescribir sizing.conf? [s/N] "; read -r r
    case "$r" in [sS]*) ;; *) echo "cancelado"; exit 0 ;; esac
fi

cp -a "$SIZING" "$SIZING.bak.$(date +%Y%m%d-%H%M%S)"
sed -i \
    -e "s|^: \"\\\${SINAGERSAT_API_WORKERS:=.*|: \"\\\${SINAGERSAT_API_WORKERS:=$API}\"|" \
    -e "s|^: \"\\\${SINAGERSAT_EMBEDDINGS_WORKERS:=.*|: \"\\\${SINAGERSAT_EMBEDDINGS_WORKERS:=$EMB}\"|" \
    -e "s|^: \"\\\${SINAGERSAT_API_LIMIT_CONCURRENCY:=.*|: \"\\\${SINAGERSAT_API_LIMIT_CONCURRENCY:=$LIMIT_CONC}\"|" \
    "$SIZING"
echo
echo "  [OK] sizing.conf actualizado (copia .bak creada)"
echo "  Aplicar:"
echo "     supervisorctl restart sinagersat:sinagersat-api sinagersat:motoria-embeddings"
