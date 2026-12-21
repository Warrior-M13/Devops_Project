#!/usr/bin/env bash
set -euo pipefail
LOG_FILE="${LOG_FILE:-/opt/devops-app/logs/healthcheck.log}"
HEALTH_URL="${HEALTH_URL:-http://127.0.0.1/health}"
DISK_WARN="${DISK_WARN:-85}"
MEM_WARN="${MEM_WARN:-85}"
CPU_WARN="${CPU_WARN:-85}"
ts() { date -u +"%Y-%m-%dT%H:%M:%SZ"; }
mkdir -p "$(dirname "$LOG_FILE")"
disk_pct=$(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}')
mem_pct=$(free | awk '/Mem:/ {printf "%.0f", ($3/$2)*100}')
awk '/^cpu / {u=$2+$4; t=$2+$4+$5; print u, t}' /proc/stat > /tmp/cpu1.$$
sleep 1
awk '/^cpu / {u=$2+$4; t=$2+$4+$5; print u, t}' /proc/stat > /tmp/cpu2.$$
cpu_pct=$(awk 'NR==FNR{u1=$1;t1=$2;next} {du=$1-u1; dt=$2-t1; printf "%.0f", (dt>0?(du/dt)*100:0)}' /tmp/cpu1.$$ /tmp/cpu2.$$)
rm -f /tmp/cpu1.$$ /tmp/cpu2.$$
http_code=$(curl -s -o /tmp/health_body.$$ -w "%{http_code}" --max-time 5 "$HEALTH_URL" || echo "000")
rm -f /tmp/health_body.$$
status="OK"; warnings=()
(( disk_pct >= DISK_WARN )) && warnings+=("DISK=${disk_pct}%>=${DISK_WARN}%")
(( mem_pct  >= MEM_WARN  )) && warnings+=("MEM=${mem_pct}%>=${MEM_WARN}%")
(( cpu_pct  >= CPU_WARN  )) && warnings+=("CPU=${cpu_pct}%>=${CPU_WARN}%")
[[ "$http_code" == "200" ]] || warnings+=("HEALTH_HTTP=${http_code}")
(( ${#warnings[@]} > 0 )) && status="WARN"
warn_str=$(IFS=';'; echo "${warnings[*]:-none}")
line="$(ts) level=${status} disk=${disk_pct}% mem=${mem_pct}% cpu=${cpu_pct}% health_http=${http_code} warnings=${warn_str}"
echo "$line" | tee -a "$LOG_FILE"
[[ "$status" == "OK" ]]
