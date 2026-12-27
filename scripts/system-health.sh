#!/usr/bin/env bash

set -uo pipefail

# Configurable warning thresholds (percentage)
CPU_THRESHOLD="${CPU_THRESHOLD:-80}"
MEMORY_THRESHOLD="${MEMORY_THRESHOLD:-80}"
DISK_THRESHOLD="${DISK_THRESHOLD:-80}"

# Track whether any threshold has been exceeded
ALERT=0

echo "========================================"
echo "       LINUX SYSTEM HEALTH REPORT"
echo "========================================"
echo "Hostname : $(hostname)"
echo "Date     : $(date)"
echo "Uptime   : $(uptime -p)"
echo "----------------------------------------"

# CPU usage: compare two readings from /proc/stat
read -r _ user1 nice1 system1 idle1 iowait1 irq1 softirq1 steal1 _ < /proc/stat
TOTAL1=$((user1 + nice1 + system1 + idle1 + iowait1 + irq1 + softirq1 + steal1))
IDLE1=$((idle1 + iowait1))

sleep 1

read -r _ user2 nice2 system2 idle2 iowait2 irq2 softirq2 steal2 _ < /proc/stat
TOTAL2=$((user2 + nice2 + system2 + idle2 + iowait2 + irq2 + softirq2 + steal2))
IDLE2=$((idle2 + iowait2))

TOTAL_DIFF=$((TOTAL2 - TOTAL1))
IDLE_DIFF=$((IDLE2 - IDLE1))

if (( TOTAL_DIFF > 0 )); then
    CPU_USAGE=$(awk -v total="$TOTAL_DIFF" -v idle="$IDLE_DIFF" \
        'BEGIN { printf "%.1f", (total-idle)*100/total }')
else
    CPU_USAGE="0.0"
fi

# Memory usage in percentage
MEMORY_USAGE=$(free | awk '/^Mem:/ { printf "%.1f", ($2-$7)*100/$2 }')

# Root filesystem disk usage
DISK_USAGE=$(df -P / | awk 'NR==2 { gsub("%","",$5); print $5 }')

echo "CPU Usage    : ${CPU_USAGE}%"
echo "Memory Usage : ${MEMORY_USAGE}%"
echo "Disk Usage   : ${DISK_USAGE}%"
echo "----------------------------------------"

# Threshold checks
if awk -v value="$CPU_USAGE" -v limit="$CPU_THRESHOLD" \
    'BEGIN { exit !(value >= limit) }'; then
    echo "WARNING: CPU usage is above the threshold!"
    ALERT=1
fi

if awk -v value="$MEMORY_USAGE" -v limit="$MEMORY_THRESHOLD" \
    'BEGIN { exit !(value >= limit) }'; then
    echo "WARNING: Memory usage is above the threshold!"
    ALERT=1
fi

if (( DISK_USAGE >= DISK_THRESHOLD )); then
    echo "WARNING: Disk usage is above the threshold!"
    ALERT=1
fi

# Top five processes by CPU usage
echo ""
echo "Top 5 Processes by CPU Usage:"
ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6

echo "----------------------------------------"

if (( ALERT == 1 )); then
    echo "Overall Status: WARNING - Attention required"
else
    echo "Overall Status: HEALTHY"
fi

echo "========================================"

exit "$ALERT"
