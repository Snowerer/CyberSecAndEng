#!/bin/bash

# Konfiguracja (limity wg przykładu z zadania 8)
CPU_THRESHOLD=50
ERROR_THRESHOLD=10
WHITELIST=" bash sleep init systemd "

# Generowanie nazwy pliku raportu z aktualną datą i czasem
TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")
REPORT_FILE="../reports/runtime_snapshot_${TIMESTAMP}.txt"

# 1. Zbieranie statystyk procesów
TOTAL_PROCESSES=$(ps -e --no-headers | wc -l)
read TOP_PID TOP_COMM TOP_CPU < <(ps -eo pid,comm,%cpu --no-headers --sort=-%cpu | head -n 1)

UNAUTH_COUNT=0
UNAUTH_DETAILS=""
while read -r pid comm; do
    if [[ ! " $WHITELIST " =~ " $comm " ]]; then
        UNAUTH_COUNT=$((UNAUTH_COUNT + 1))
        # Zapisujemy szczegóły każdego nieautoryzowanego procesu
        UNAUTH_DETAILS+="$(printf "PID=%s PROC=%s\n" "$pid" "$comm")"
    fi
done < <(ps -eo pid,comm --no-headers)

# 2. Zbieranie statystyk logów
TOTAL_ERRORS=0
LOG_SUMMARY=""
MAX_ERRORS=-1
MOST_UNSTABLE_LOG=""
LOG_ANOMALY=0

for log_file in ../logs/*.log; do
    if [ -f "$log_file" ]; then
        base_name=$(basename "$log_file")
        err_count=$(grep -c "ERROR" "$log_file")
        TOTAL_ERRORS=$((TOTAL_ERRORS + err_count))
        LOG_SUMMARY+="$(printf "%s: %s ERROR entries\n" "$base_name" "$err_count")"
        
        if [ "$err_count" -gt "$ERROR_THRESHOLD" ]; then
            LOG_ANOMALY=1
        fi

        if [ "$err_count" -gt "$MAX_ERRORS" ]; then
            MAX_ERRORS=$err_count
            MOST_UNSTABLE_LOG="$base_name ($err_count ERROR entries)"
        fi
    fi
done

# 3. Ewaluacja wskaźników
INDICATORS=0
HIGH_CPU_TRIGGER=0

# Używamy awk do porównania ułamków
IS_HIGH_CPU=$(echo "$TOP_CPU $CPU_THRESHOLD" | awk '{if ($1 > $2) print 1; else print 0}')
if [ "$IS_HIGH_CPU" -eq 1 ]; then
    INDICATORS=$((INDICATORS + 1))
    HIGH_CPU_TRIGGER=1
fi

if [ "$UNAUTH_COUNT" -gt 0 ]; then
    INDICATORS=$((INDICATORS + 1))
fi

if [ "$LOG_ANOMALY" -eq 1 ]; then
    INDICATORS=$((INDICATORS + 1))
fi

# Ocena klasyfikacji incydentu
if [ "$INDICATORS" -eq 0 ]; then
    STATUS="NORMAL"
    STATUS_DESC="no suspicious indicators were observed"
elif [ "$INDICATORS" -eq 1 ]; then
    STATUS="WARNING"
    STATUS_DESC="exactly one suspicious indicator was observed"
else
    STATUS="CRITICAL"
    STATUS_DESC="at least two suspicious indicators were observed simultaneously"
fi

# 4. Generowanie raportu na ekran i bezpośrednio do pliku
{
    echo "Runtime Security Snapshot"
    echo "========"
    echo "Date and time: $(date +"%Y-%m-%d %H:%M:%S")"
    echo "Total active processes: $TOTAL_PROCESSES"
    echo "Top CPU process: PID=$TOP_PID PROC=$TOP_COMM CPU=$TOP_CPU%"
    echo "Unauthorized processes: $UNAUTH_COUNT"
    echo "Total ERROR entries across all logs: $TOTAL_ERRORS"
    echo "Incident classification: $STATUS"
    echo "Classification summary: $STATUS_DESC"
    echo ""
    echo "Thresholds:"
    echo "- CPU threshold: $CPU_THRESHOLD%"
    echo "- ERROR threshold per log: $ERROR_THRESHOLD"
    echo ""
    echo "Triggered indicators:"
    if [ "$HIGH_CPU_TRIGGER" -eq 1 ]; then
        echo "- high CPU: top process $TOP_COMM (PID=$TOP_PID) uses $TOP_CPU% > threshold $CPU_THRESHOLD%"
    fi
    if [ "$UNAUTH_COUNT" -gt 0 ]; then
        echo "- unauthorized processes detected: $UNAUTH_COUNT"
    fi
    if [ "$LOG_ANOMALY" -eq 1 ]; then
        echo "- log anomaly: at least one mission log exceeds ERROR threshold $ERROR_THRESHOLD"
    fi
    if [ "$INDICATORS" -eq 0 ]; then
        echo "None"
    fi
    echo ""
    echo "Log summary:"
    echo -e "$LOG_SUMMARY"
    echo "Most unstable log: $MOST_UNSTABLE_LOG"
    echo ""
    echo "Unauthorized process details:"
    echo -e "$UNAUTH_DETAILS"
} | tee "$REPORT_FILE"

echo ""
echo ">>> Snapshot saved to $REPORT_FILE <<<"
