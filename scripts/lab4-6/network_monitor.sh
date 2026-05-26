#!/bin/bash
# Skrypt do monitorowania sieci w czasie (Zadanie 8 z laboratorium)

# Konfiguracja interwału (domyślnie 5 sekund, jeśli nie podano inaczej)
INTERVAL=${1:-5}

# Tworzenie nazwy pliku raportu z aktualną datą w folderze reports/
REPORT_FILE="../reports/network_monitor_$(date +%Y%m%d_%H%M%S).log"

# Upewniamy się, że folder reports istnieje
mkdir -p ../reports

echo "Rozpoczynam monitorowanie sieci co $INTERVAL sekund..."
echo "Zapisuję logi do pliku: $REPORT_FILE"
echo "Naciśnij Ctrl+C, aby bezpiecznie zatrzymać."
echo "--------------------------------------------------------"

# Nieskończona pętla monitorująca
while true; do
    TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

    # 1. Nasłuchujące usługi (wyciągamy tylko liczbę)
    OUT_LISTEN=$(./listening_service_audit.sh 2>/dev/null | grep "TOTAL LISTENING SERVICES")
    LISTEN=${OUT_LISTEN##*: }
    [ -z "$LISTEN" ] && LISTEN=0

    # 2. Ustanowione połączenia
    OUT_ESTAB=$(./established_connection_audit.sh 2>/dev/null | grep "TOTAL ESTABLISHED CONNECTIONS")
    ESTAB=${OUT_ESTAB##*: }
    [ -z "$ESTAB" ] && ESTAB=0

    # 3. Zewnętrznie wyeksponowane nieoczekiwane porty
    OUT_EXPOSED=$(./external_port_exposure_audit.sh 2>/dev/null | grep "TOTAL UNEXPECTED EXPOSED PORTS")
    EXPOSED=${OUT_EXPOSED##*: }
    [ -z "$EXPOSED" ] && EXPOSED=0

    # 4. Podejrzane połączenia
    OUT_SUSP=$(./suspicious_remote_connection_audit.sh 2>/dev/null | grep "TOTAL SUSPICIOUS REMOTE CONNECTIONS")
    SUSP=${OUT_SUSP##*: }
    [ -z "$SUSP" ] && SUSP=0

    # 5. Aktualna klasyfikacja incydentu
    OUT_CLASS=$(./network_incident_classifier.sh 2>/dev/null | grep "FINAL CLASSIFICATION")
    CLASS=${OUT_CLASS##*: }
    [ -z "$CLASS" ] && CLASS="UNKNOWN"

    # Formatowanie pojedynczej linii logu zgodnie z instrukcją
    LOG_ENTRY="$TIMESTAMP LISTEN=$LISTEN ESTAB=$ESTAB EXPOSED=$EXPOSED SUSPICIOUS=$SUSP CLASS=$CLASS"
    
    # Wyświetlanie na ekranie oraz dopisywanie do pliku
    echo "$LOG_ENTRY"
    echo "$LOG_ENTRY" >> "$REPORT_FILE"

    # Czekamy określoną liczbę sekund przed kolejną iteracją
    sleep "$INTERVAL"
done
