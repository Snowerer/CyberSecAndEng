#!/bin/bash

# Parametry do analizy (takie jak testowaliśmy)
CPU_THRESHOLD=20
ERROR_THRESHOLD=3
WHITELIST=" bash sleep init systemd "

# Generowanie nazwy pliku raportu z aktualną datą i czasem
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
REPORT_FILE="../reports/runtime_monitor_${TIMESTAMP}.txt"

# Upewniamy się, że folder reports istnieje
mkdir -p ../reports

echo "Starting monitoring loop..."
echo "Interval: 5s"
echo "Output: $REPORT_FILE"
echo "Using: ./incident_classifier.sh"
echo "Press Ctrl+C to stop."

# Zapisujemy nagłówek
echo "===== Monitoring started: $(date +"%Y-%m-%d %H:%M:%S") =====" | tee -a "$REPORT_FILE"

# Nieskończona pętla (while true)
while true; do
    CURRENT_TIME=$(date +"%Y-%m-%d %H:%M:%S")

    # 1. Wyciągnięcie procesu z najwyższym zużyciem procesora
    # Używamy read, żeby przypisać wyniki od razu do zmiennych
    read TOP_PID TOP_COMM TOP_CPU < <(ps -eo pid,comm,%cpu --no-headers --sort=-%cpu | head -n 1)

    # 2. Zliczenie nieautoryzowanych procesów
    UNAUTH_COUNT=0
    while read -r comm; do
        if [[ ! " $WHITELIST " =~ " $comm " ]]; then
            UNAUTH_COUNT=$((UNAUTH_COUNT + 1))
        fi
    done < <(ps -eo comm --no-headers)

    # 3. Sprawdzenie, czy jest anomalia w logach
    LOG_ANOMALY="NO"
    for log_file in ../logs/*.log; do
        if [ -f "$log_file" ]; then
            err_count=$(grep -c "ERROR" "$log_file")
            if [ "$err_count" -gt "$ERROR_THRESHOLD" ]; then
                LOG_ANOMALY="YES"
                break
            fi
        fi
    done

    # 4. Sprawdzenie ogólnego statusu korzystając ze skryptu z Zadania 6
    STATUS=$(./incident_classifier.sh "$CPU_THRESHOLD" "$ERROR_THRESHOLD")

    # Zbudowanie linii logu
    LOG_LINE="[$CURRENT_TIME] TOP_CPU: $TOP_COMM (PID=$TOP_PID, CPU=${TOP_CPU}%) | UNAUTHORIZED: $UNAUTH_COUNT | LOG_ANOMALY: $LOG_ANOMALY | STATUS: $STATUS"

    # Wyświetlenie na ekranie i dopisanie (flaga -a) do pliku
    echo "$LOG_LINE" | tee -a "$REPORT_FILE"

    # Pauza na 5 sekund
    sleep 5
done
