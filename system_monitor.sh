
#!/bin/bash

# Linux System Monitoring Tool
# Author:Md.Siam

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

LOG_FILE="$SCRIPT_DIR/logs/system-monitor.log"
REPORT_FILE="$SCRIPT_DIR/reports/health-report.txt"

CPU_THRESHOLD=80
MEM_THRESHOLD=80
DISK_THRESHOLD=85

mkdir -p logs reports

# Calculate CPU usage using /proc/stat
read -r cpu user nice system idle iowait irq softirq steal rest < /proc/stat

IDLE1=$((idle + iowait))
TOTAL1=$((user + nice + system + idle + iowait + irq + softirq + steal))

sleep 1

read -r cpu user nice system idle iowait irq softirq steal rest < /proc/stat

IDLE2=$((idle + iowait))
TOTAL2=$((user + nice + system + idle + iowait + irq + softirq + steal))

CPU_USAGE=$(awk -v t1="$TOTAL1" -v t2="$TOTAL2" \
-v i1="$IDLE1" -v i2="$IDLE2" \
'BEGIN {if(t2==t1) print 0; else printf "%.2f", (1-(i2-i1)/(t2-t1))*100}')

# Calculate memory usage
MEMORY=$(awk '
/MemTotal/ {total=$2}
/MemAvailable/ {available=$2}
END {printf "%.2f", (total-available)/total*100}
' /proc/meminfo)

# Calculate disk usage
DISK_USAGE=$(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}')

# System load average
LOAD_AVG=$(awk '{print $1, $2, $3}' /proc/loadavg)

# Generate monitoring report
{
    echo "======================================"
    echo "       LINUX SYSTEM HEALTH REPORT"
    echo "======================================"

    echo "Date: $(date)"
    echo "Hostname: $(hostname)"

    echo ""
    echo "CPU Usage: ${CPU_USAGE}%"
    echo "Memory Usage: ${MEMORY}%"
    echo "Disk Usage: ${DISK_USAGE}%"
    echo "Load Average: ${LOAD_AVG}"

    echo ""
    echo "RESOURCE ALERTS"
    echo "--------------------------------------"

    if awk -v v="$CPU_USAGE" -v t="$CPU_THRESHOLD" 'BEGIN {exit !(v>=t)}'; then
        echo "[WARNING] High CPU usage!"
    else
        echo "[OK] CPU usage is normal."
    fi

    if awk -v v="$MEMORY" -v t="$MEM_THRESHOLD" 'BEGIN {exit !(v>=t)}'; then
        echo "[WARNING] High memory usage!"
    else
        echo "[OK] Memory usage is normal."
    fi

    if [ "$DISK_USAGE" -ge "$DISK_THRESHOLD" ]; then
        echo "[WARNING] High disk usage!"
    else
        echo "[OK] Disk usage is normal."
    fi

    echo ""
    echo "TOP 5 CPU CONSUMING PROCESSES"
    echo "--------------------------------------"

    ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -6

    echo ""
    echo "VMSTAT SYSTEM INFORMATION"
    echo "--------------------------------------"

    if command -v vmstat >/dev/null 2>&1; then
        vmstat 1 2 | tail -1
    else
        echo "vmstat is not installed."
    fi

    echo ""
    echo "======================================"
    echo "          REPORT COMPLETED"
    echo "======================================"

} | tee -a "$LOG_FILE" "$REPORT_FILE"

