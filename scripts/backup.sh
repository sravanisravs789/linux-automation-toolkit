#!/usr/bin/env bash
set -euo pipefail
umask 077   # backups readable only by the owner

SOURCE_DIR=${SOURCE_DIR:-/etc/cron.d}
BACKUP_DIR=${BACKUP_DIR:-/var/backups/devops-toolkit}
KEEP_DAYS=${KEEP_DAYS:-7}

[[ -d $SOURCE_DIR ]] || { echo "ERROR: $SOURCE_DIR not found" >&2; exit 1; }
mkdir -p "$BACKUP_DIR"

base=$(basename "$SOURCE_DIR")
name="${base}-$(date +%F_%H%M%S).tar.gz"

tar -czf "$BACKUP_DIR/$name" -C "$(dirname "$SOURCE_DIR")" "$base"
(cd "$BACKUP_DIR" && sha256sum "$name" > "$name.sha256")

find "$BACKUP_DIR" -type f -name "${base}-*.tar.gz*" -mtime +"$KEEP_DAYS" -delete
echo "Backup created: $BACKUP_DIR/$name"
