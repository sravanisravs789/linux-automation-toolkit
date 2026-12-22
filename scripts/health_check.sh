#!/usr/bin/env bash
set -uo pipefail

DISK_LIMIT=${DISK_LIMIT:-80}
MEM_LIMIT=${MEM_LIMIT:-80}
SERVICES=(cron snap.amazon-ssm-agent.amazon-ssm-agent)
STATUS=0

report() {  # usage: report OK|ALERT message
  printf '%s [%s] %s\n' "$(date '+%F %T')" "$1" "$2"
  if [[ $1 == ALERT ]]; then STATUS=1; fi
}

disk=$(df -P / | awk 'NR==2 {gsub("%",""); print $5}')
if (( disk >= DISK_LIMIT )); then report ALERT "Disk ${disk}%"; else report OK "Disk ${disk}%"; fi

mem=$(free | awk '/^Mem:/ {printf "%d", ($2-$7)*100/$2}')
if (( mem >= MEM_LIMIT )); then report ALERT "Memory ${mem}%"; else report OK "Memory ${mem}%"; fi

for svc in "${SERVICES[@]}"; do
  if systemctl is-active --quiet "$svc"; then
    report OK "$svc running"
  else
    report ALERT "$svc down"
  fi
done

exit "$STATUS"
