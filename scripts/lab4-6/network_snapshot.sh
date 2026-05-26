#!/bin/bash
# Skrypt generujący migawkę stanu sieci (Zadanie 9 z laboratorium)

TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

# 1. Nasłuchujące usługi
LISTEN=$(./listening_service_audit.sh 2>/dev/null | grep "TOTAL LISTENING SERVICES" | awk '{print $NF}')
[ -z "$LISTEN" ] && LISTEN=0

# 2. Ustanowione połączenia
ESTAB_OUT=$(./established_connection_audit.sh 2>/dev/null)
ESTAB=$(echo "$ESTAB_OUT" | grep "TOTAL ESTABLISHED CONNECTIONS" | awk '{print $NF}')
[ -z "$ESTAB" ] && ESTAB=0

# 3. Zewnętrznie wyeksponowane nieoczekiwane porty
EXPOSED=$(./external_port_exposure_audit.sh 2>/dev/null | grep "TOTAL UNEXPECTED EXPOSED PORTS" | awk '{print $NF}')
[ -z "$EXPOSED" ] && EXPOSED=0

# 4. Podejrzane połączenia zdalne
SUSP=$(./suspicious_remote_connection_audit.sh 2>/dev/null | grep "TOTAL SUSPICIOUS REMOTE CONNECTIONS" | awk '{print $NF}')
[ -z "$SUSP" ] && SUSP=0

# 5. Proces z największą liczbą połączeń (Top Process)
if [ "$ESTAB" -eq 0 ]; then
    TOP_PROCESS="NONE (No established connections)"
else
    # Wyciągamy proces i PID (dwie ostatnie kolumny), zliczamy wystąpienia i sortujemy malejąco
    TOP_LINE=$(echo "$ESTAB_OUT" | grep "^ESTABLISHED CONNECTION:" | awk '{print $(NF-1)"/"$NF}' | sort | uniq -c | sort -nr | head -n 1)
    
    COUNT=$(echo "$TOP_LINE" | awk '{print $1}')
    PROC_PID=$(echo "$TOP_LINE" | awk '{print $2}')
    TOP_PROCESS="$PROC_PID ($COUNT)"
fi

# 6. Klasyfikacja incydentu
CLASS=$(./network_incident_classifier.sh 2>/dev/null | grep "FINAL CLASSIFICATION" | awk '{print $NF}')
[ -z "$CLASS" ] && CLASS="UNKNOWN"

# Formatowanie wyświetlania zgodnie z wymogami instrukcji
echo "=== NETWORK SNAPSHOT ==="
echo "TIME: $TIMESTAMP"
echo "LISTENING SERVICES: $LISTEN"
echo "ESTABLISHED CONNECTIONS: $ESTAB"
echo "UNEXPECTED EXPOSED PORTS: $EXPOSED"
echo "SUSPICIOUS REMOTE CONNECTIONS: $SUSP"
echo "TOP PROCESS BY ESTABLISHED CONNECTIONS: $TOP_PROCESS"
echo "CLASSIFICATION: $CLASS"
