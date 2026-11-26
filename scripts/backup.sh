#!/usr/bin/env bash
set -euo pipefail

# Resolve repository root regardless of where the script is invoked from
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

DATA_DIR="$PROJECT_DIR/data-vanilla"
BACKUP_DIR="$PROJECT_DIR/BACKUPS"
TIMESTAMP="$(date +%F_%H-%M-%S)"
BACKUP_FILE="$BACKUP_DIR/minecraft_backup_${TIMESTAMP}.tar.gz"
RETENTION_COUNT=7

if [[ ! -d "$DATA_DIR" ]]; then
  echo "Error: Data directory not found at $DATA_DIR" >&2
  exit 1
fi

mkdir -p "$BACKUP_DIR"

echo "[$(date +%F\ %T)] Starting backup of $DATA_DIR..."
tar -czf "$BACKUP_FILE" -C "$PROJECT_DIR" "data-vanilla"
echo "[$(date +%F\ %T)] Backup created: $BACKUP_FILE"

# Keep only the most recent $RETENTION_COUNT backups
ls -1t "$BACKUP_DIR"/minecraft_backup_*.tar.gz 2>/dev/null \
  | tail -n +"$((RETENTION_COUNT + 1))" \
  | xargs -r rm -f

echo "[$(date +%F\ %T)] Rotation complete (retaining last $RETENTION_COUNT backups)."
