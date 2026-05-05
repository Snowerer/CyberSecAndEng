#!/bin/bash
# Skrypt do klasyfikacji incydentów (Zadanie 7 z laboratorium)

# 1. Sprawdzanie nieoczekiwanych portów (korzystamy ze skryptu z Zadania 3)
PORTS_OUT=$(./external_port_exposure_audit.sh 2>/dev/null)
if echo "$PORTS_OUT" | grep -q "TOTAL UNEXPECTED EXPOSED PORTS"; then
    PORTS_STATUS="ACTIVE"
else
    PORTS_STATUS="INACTIVE"
fi

# 2. Sprawdzanie podejrzanych połączeń zdalnych (korzystamy ze skryptu z Zadania 6)
CONN_OUT=$(./suspicious_remote_connection_audit.sh 2>/dev/null)
if echo "$CONN_OUT" | grep -q "TOTAL SUSPICIOUS REMOTE CONNECTIONS"; then
    CONN_STATUS="ACTIVE"
else
    CONN_STATUS="INACTIVE"
fi

# 3. Sprawdzanie procesów obciążających CPU (powrót do Lab 4 - szukamy zużycia > 80%)
HIGH_CPU=$(ps -eo %cpu,pid,cmd --sort=-%cpu | awk 'NR>1 && $1+0 > 80.0 {print $0}')
if [ -n "$HIGH_CPU" ]; then
    CPU_STATUS="ACTIVE"
else
    CPU_STATUS="INACTIVE"
fi

# 4. Sprawdzanie anomalii w logach (powrót do Lab 4 - szukamy słowa ERROR w folderze logs/)
LOG_ANOMALY=$(grep -r "ERROR" ../logs/ 2>/dev/null)
if [ -n "$LOG_ANOMALY" ]; then
    LOG_STATUS="ACTIVE"
else
    LOG_STATUS="INACTIVE"
fi

# Zliczanie aktywnych wskaźników
ACTIVE_COUNT=0
[ "$PORTS_STATUS" == "ACTIVE" ] && ((ACTIVE_COUNT++))
[ "$CONN_STATUS" == "ACTIVE" ] && ((ACTIVE_COUNT++))
[ "$CPU_STATUS" == "ACTIVE" ] && ((ACTIVE_COUNT++))
[ "$LOG_STATUS" == "ACTIVE" ] && ((ACTIVE_COUNT++))

# Klasyfikacja końcowa systemu
if [ "$ACTIVE_COUNT" -eq 0 ]; then
    CLASSIFICATION="NORMAL"
elif [ "$ACTIVE_COUNT" -eq 1 ]; then
    CLASSIFICATION="WARNING"
else
    CLASSIFICATION="CRITICAL"
fi

# Wyświetlanie sformatowanego podsumowania
echo "=== INCIDENT CLASSIFICATION ==="
echo "UNEXPECTED EXPOSED PORTS: $PORTS_STATUS"
echo "SUSPICIOUS REMOTE CONNECTIONS: $CONN_STATUS"
echo "HIGH CPU PROCESSES: $CPU_STATUS"
echo "LOG ANOMALIES: $LOG_STATUS"
echo "-------------------------------"
echo "TOTAL ACTIVE INDICATORS: $ACTIVE_COUNT"
echo "FINAL CLASSIFICATION: $CLASSIFICATION"
