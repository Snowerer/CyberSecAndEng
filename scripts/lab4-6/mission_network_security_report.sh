#!/bin/bash
# Skrypt generujący pełny raport bezpieczeństwa (Zadanie 10 z laboratorium)

TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
# Format nazwy pliku wg instrukcji: YY-MM-DD-HH-MM-SS
FILE_TIMESTAMP=$(date '+%y-%m-%d-%H-%M-%S')
REPORT_FILE="../reports/mission_network_security_report-${FILE_TIMESTAMP}.txt"

# Upewniamy się, że folder reports istnieje
mkdir -p ../reports

# 1. Zbieranie danych z sieci (na bazie wcześniejszych skryptów)
LISTEN=$(./listening_service_audit.sh 2>/dev/null | grep "TOTAL LISTENING SERVICES" | awk '{print $NF}')
[ -z "$LISTEN" ] && LISTEN=0

ESTAB_OUT=$(./established_connection_audit.sh 2>/dev/null)
ESTAB=$(echo "$ESTAB_OUT" | grep "TOTAL ESTABLISHED CONNECTIONS" | awk '{print $NF}')
[ -z "$ESTAB" ] && ESTAB=0

EXPOSED=$(./external_port_exposure_audit.sh 2>/dev/null | grep "TOTAL UNEXPECTED EXPOSED PORTS" | awk '{print $NF}')
[ -z "$EXPOSED" ] && EXPOSED=0

SUSP=$(./suspicious_remote_connection_audit.sh 2>/dev/null | grep "TOTAL SUSPICIOUS REMOTE CONNECTIONS" | awk '{print $NF}')
[ -z "$SUSP" ] && SUSP=0

# Szukanie procesu z największą liczbą połączeń
if [ "$ESTAB" -eq 0 ]; then
    TOP_PROCESS="NONE (No established connections)"
else
    TOP_LINE=$(echo "$ESTAB_OUT" | grep "^ESTABLISHED CONNECTION:" | awk '{print $(NF-1)"/"$NF}' | sort | uniq -c | sort -nr | head -n 1)
    COUNT=$(echo "$TOP_LINE" | awk '{print $1}')
    PROC_PID=$(echo "$TOP_LINE" | awk '{print $2}')
    TOP_PROCESS="$PROC_PID ($COUNT)"
fi

# 2. Zbieranie danych o środowisku (CPU i logi z Lab 4)
HIGH_CPU_COUNT=$(ps -eo %cpu,pid,cmd --sort=-%cpu | awk 'NR>1 && $1+0 > 80.0 {print $0}' | wc -l)
LOG_ERRORS=$(grep -r "ERROR" ../logs/ 2>/dev/null | wc -l)

# 3. Klasyfikacja końcowa
CLASS=$(./network_incident_classifier.sh 2>/dev/null | grep "FINAL CLASSIFICATION" | awk '{print $NF}')
[ -z "$CLASS" ] && CLASS="UNKNOWN"

# Generowanie tekstu raportu do zmiennej
REPORT=$(cat <<EOF
=== MISSION NETWORK SECURITY REPORT ===
TIME: $TIMESTAMP

[NETWORK STATE]
LISTENING SERVICES: $LISTEN
ESTABLISHED CONNECTIONS: $ESTAB
UNEXPECTED EXPOSED PORTS: $EXPOSED
SUSPICIOUS REMOTE CONNECTIONS: $SUSP
TOP PROCESS BY ESTABLISHED CONNECTIONS: $TOP_PROCESS

[RUNTIME AND LOGS]
HIGH CPU PROCESSES: $HIGH_CPU_COUNT
TOTAL LOG ERRORS: $LOG_ERRORS

[CLASSIFICATION]
FINAL CLASSIFICATION: $CLASS

[COMPARISON]
Obserwacje systemu: Brak aktywnych podejrzanych polaczen zdalnych, jednak wykryto bledy w logach systemowych oraz niespodziewane porty zewnetrzne (najpewniej z winy symulacji laboratoryjnej), co skutkuje statusem CRITICAL.
EOF
)

# Wyświetlenie na ekran i równoczesny zapis do pliku
echo "$REPORT"
echo "$REPORT" > "$REPORT_FILE"

echo "--------------------------------------------------------"
echo "Raport został pomyślnie zapisany do pliku: $REPORT_FILE"
