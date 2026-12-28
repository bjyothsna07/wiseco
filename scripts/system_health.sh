
#!/bin/bash

# Thresholds
CPU_THRESHOLD=80
MEM_THRESHOLD=80
DISK_THRESHOLD=80
PROC_THRESHOLD=300
LOG_FILE="/tmp/system_health.log"

TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")

log_alert() {
    local message="$1"
    echo "[$TIMESTAMP] ALERT: $message" | tee -a "$LOG_FILE"
}

log_info() {
    local message="$1"
    echo "[$TIMESTAMP] INFO: $message" | tee -a "$LOG_FILE"
}

# 1. CPU Usage (%)
CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print 100 - $8}' | cut -d'.' -f1)
if [ "$CPU_USAGE" -gt "$CPU_THRESHOLD" ]; then
    log_alert "High CPU usage detected: ${CPU_USAGE}% (Threshold: ${CPU_THRESHOLD}%)"
else
    log_info "CPU usage normal: ${CPU_USAGE}%"
fi

# 2. Memory Usage (%)
MEM_USAGE=$(free | awk '/Mem:/ {printf("%.0f", $3/$2 * 100)}')
if [ "$MEM_USAGE" -gt "$MEM_THRESHOLD" ]; then
    log_alert "High Memory usage detected: ${MEM_USAGE}% (Threshold: ${MEM_THRESHOLD}%)"
else
    log_info "Memory usage normal: ${MEM_USAGE}%"
fi

# 3. Disk Usage (%) on root partition
DISK_USAGE=$(df / | awk 'NR==2 {print $5}' | tr -d '%')
if [ "$DISK_USAGE" -gt "$DISK_THRESHOLD" ]; then
    log_alert "High Disk usage detected on /: ${DISK_USAGE}% (Threshold: ${DISK_THRESHOLD}%)"
else
    log_info "Disk usage normal on /: ${DISK_USAGE}%"
fi

# 4. Running Processes count
PROC_COUNT=$(ps -e --no-headers | wc -l)
if [ "$PROC_COUNT" -gt "$PROC_THRESHOLD" ]; then
    log_alert "High number of running processes: ${PROC_COUNT} (Threshold: ${PROC_THRESHOLD})"
else
    log_info "Running processes count normal: ${PROC_COUNT}"
fi
