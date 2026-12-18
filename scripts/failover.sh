#!/bin/bash
# failover.sh - promueve pg2 a primario y mide el tiempo (HU-10, CP-10)
# Ejecutar en pg2:  sudo failover.sh
set -euo pipefail
PSQL="sudo -u postgres psql -Atq"
T0=$(date +%s.%N)
echo "[$(date -u +%FT%TZ)] Inicio del failover en $(hostname)"
if [ "$($PSQL -c 'SELECT pg_is_in_recovery();')" != "t" ]; then
  echo "Este servidor ya es primario; no hay nada que promover."; exit 1
fi
[ "$($PSQL -c 'SELECT pg_promote(true, 60);')" = "t" ] || { echo "La promocion fallo"; exit 1; }
$PSQL -c "CREATE TABLE IF NOT EXISTS prueba_failover (id serial PRIMARY KEY, nota text, creado timestamptz DEFAULT now());"
$PSQL -c "INSERT INTO prueba_failover (nota) VALUES ('escritura tras failover');"
T1=$(date +%s.%N)
echo "[$(date -u +%FT%TZ)] pg2 acepta escrituras"
awk -v a="$T0" -v b="$T1" 'BEGIN{printf "Tiempo de failover: %.2f s (limite 60 s)\n", b-a}'
