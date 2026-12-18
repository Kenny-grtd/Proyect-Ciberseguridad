#!/bin/bash
# respaldo_pg.sh - pg_dump con hash sha256 (HU-02, TK-28)
# Ejecutar en el primario:  sudo respaldo_pg.sh
set -euo pipefail
DESTINO=/srv/pgcifrado/respaldos
BASE=postgres
TS=$(date -u +%Y%m%dT%H%M%SZ)
ARCHIVO="$DESTINO/${BASE}_${TS}.dump"

if ! mountpoint -q /srv/pgcifrado; then
  echo "ERROR: /srv/pgcifrado no esta montado (abrir pgcifrado primero)"; exit 1
fi

echo "[$(date -u +%FT%TZ)] Inicio de respaldo en $(hostname)"
sudo -u postgres pg_dump -Fc -d "$BASE" -f "$ARCHIVO"
( cd "$DESTINO" && sha256sum "$(basename "$ARCHIVO")" > "$(basename "$ARCHIVO").sha256" )
chown postgres:postgres "$ARCHIVO" "$ARCHIVO.sha256"
chmod 600 "$ARCHIVO" "$ARCHIVO.sha256"
( cd "$DESTINO" && sha256sum -c "$(basename "$ARCHIVO").sha256" )
echo "[$(date -u +%FT%TZ)] Respaldo listo: $ARCHIVO"
