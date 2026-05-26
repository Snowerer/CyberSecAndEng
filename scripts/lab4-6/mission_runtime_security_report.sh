#!/bin/bash

# Konfiguracja progów (wg wcześniejszych założeń)
CPU_THRESHOLD=20
ERROR_THRESHOLD=3
WHITELIST_PATTERN="bash|sleep|init|systemd|cron|dbus|rsyslog|agetty|unattended|SessionLeader|Relay|login|pam|runtime|incident|ps|awk|grep|tail|head|mission"

# 1. Przygotowanie pliku raportu
TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")
REPORT_FILE="../reports/mission_runtime_security_report_${TIMESTAMP}.txt"

# 2. Zliczanie plików logów i błędów w logach
LOG_FILES_COUNT=0
TOTAL_ERRORS=0
MAX_ERRORS=-1
MOST_UNSTABLE_LOG=""

for log_file in ../logs/*.log; do
    if [ -f "$log_file" ]; then
        LOG_FILES_COUNT=$((LOG_FILES_COUNT + 1))
        base_name=$(basename "$log_file")
        err_count=$(grep -c "ERROR" "$log_file")
        TOTAL_ERRORS=$((TOTAL_ERRORS + err_count))
        
        if [ "$err_count" -gt "$MAX_ERRORS" ]; then
            MAX_ERRORS=$err_count
            MOST_UNSTABLE_LOG=$base_name
        fi
    fi
done

# 3. Zliczanie procesów ogółem
TOTAL_PROCESSES=$(ps -e --no-headers | wc -l)

# 4. Zliczanie procesów nieautoryzowanych i wysokiego użycia CPU
UNAUTH_COUNT=0
HIGH_CPU_COUNT=0
read TOP_COMM < <(ps -eo comm --no-headers --sort=-%cpu | head -n 1)

while read -r cpu comm; do
    # Sprawdzanie zużycia CPU
    IS_HIGH=$(echo "$cpu $CPU_THRESHOLD" | awk '{if ($1 > $2) print 1; else print 0}')
    if [ "$IS_HIGH" -eq 1 ]; then
        HIGH_CPU_COUNT=$((HIGH_CPU_COUNT + 1))
    fi

    # Sprawdzanie nieautoryzowanych procesów
    if [[ ! "$comm" =~ $WHITELIST_PATTERN ]]; then
        UNAUTH_COUNT=$((UNAUTH_COUNT + 1))
    fi
done < <(ps -eo %cpu,comm --no-headers)

# 5. Ewaluacja wskaźników i końcowa klasyfikacja (logika z incident_classifier)
INDICATORS=0

if [ "$HIGH_CPU_COUNT" -gt 0 ]; then
    INDICATORS=$((INDICATORS + 1))
fi

if [ "$UNAUTH_COUNT" -gt 0 ]; then
    INDICATORS=$((INDICATORS + 1))
fi

if [ "$MAX_ERRORS" -gt "$ERROR_THRESHOLD" ]; then
    INDICATORS=$((INDICATORS + 1))
fi

if [ "$INDICATORS" -eq 0 ]; then
    STATUS="NORMAL"
elif [ "$INDICATORS" -eq 1 ]; then
    STATUS="WARNING"
else
    STATUS="CRITICAL"
fi

# 6. Generowanie i zapisywanie raportu
{
    echo "MISSION RUNTIME SECURITY REPORT"
    echo "Generated at: $TIMESTAMP"
    echo "Processed log files: $LOG_FILES_COUNT"
    echo "Active processes: $TOTAL_PROCESSES"
    echo "Unauthorized processes: $UNAUTH_COUNT"
    echo "High CPU processes: $HIGH_CPU_COUNT"
    echo "ERROR entries: $TOTAL_ERRORS"
    echo "Most unstable log: $MOST_UNSTABLE_LOG"
    echo "Top CPU process: $TOP_COMM"
    echo "Incident classification: $STATUS"
} | tee "$REPORT_FILE"

echo ""
echo "Raport zapisany do: $REPORT_FILE"
