#!/usr/bin/env bash
set -euo pipefail

LOG_DIR=${LOG_DIR:-/var/log/devops-toolkit}
COMPRESS_DAYS=${COMPRESS_DAYS:-7}
DELETE_DAYS=${DELETE_DAYS:-30}
DRY_RUN=${DRY_RUN:-true}

[[ -d $LOG_DIR ]] || { echo "ERROR: $LOG_DIR not found" >&2; exit 1; }
LOG_DIR=$(realpath "$LOG_DIR")
case $LOG_DIR in
  /|/etc|/usr|/home|/var|/var/log) echo "ERROR: refusing $LOG_DIR" >&2; exit 1 ;;
esac

if [[ $DRY_RUN != false ]]; then
  echo "DRY RUN - would delete:"
  find "$LOG_DIR" -type f -name '*.log.gz' -mtime +"$DELETE_DAYS" -print
  echo "DRY RUN - would compress:"
  find "$LOG_DIR" -type f -name '*.log' -mtime +"$COMPRESS_DAYS" -print
else
  echo "Deleting:"
  find "$LOG_DIR" -type f -name '*.log.gz' -mtime +"$DELETE_DAYS" -print -delete
  echo "Compressing:"
  find "$LOG_DIR" -type f -name '*.log' -mtime +"$COMPRESS_DAYS" -print -exec gzip {} \;
fi
