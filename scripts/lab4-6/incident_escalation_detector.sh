#!/bin/bash

# Parametry jak poprzednio
CPU_THRESHOLD=20
ERROR_THRESHOLD=3

echo "Starting escalation detection..."
echo "Waiting for an incident to escalate..."

# Pobieramy status początkowy
PREV_STATUS=$(./incident_classifier.sh "$CPU_THRESHOLD" "$ERROR_THRESHOLD")
echo "Initial status: $PREV_STATUS"

# Funkcja przypisująca "wagę" statusowi, żeby łatwiej sprawdzać, czy to eskalacja
get_status_level() {
    case "$1" in
        "NORMAL") echo 0 ;;
        "WARNING") echo 1 ;;
        "CRITICAL") echo 2 ;;
        *) echo -1 ;;
    esac
}

PREV_LEVEL=$(get_status_level "$PREV_STATUS")

# Nieskończona pętla monitorująca (odświeżanie co 3 sekundy)
while true; do
    sleep 3
    
    # Pobieranie obecnego statusu
    CURRENT_STATUS=$(./incident_classifier.sh "$CPU_THRESHOLD" "$ERROR_THRESHOLD")
    CURRENT_LEVEL=$(get_status_level "$CURRENT_STATUS")
    
    # Sprawdzenie, czy nowy poziom jest wyższy od poprzedniego
    if [ "$CURRENT_LEVEL" -gt "$PREV_LEVEL" ]; then
        ESCALATION_TIME=$(date +"%Y-%m-%d %H:%M:%S")
        
        echo ""
        echo "ESCALATION DETECTED:"
        echo "Time: $ESCALATION_TIME"
        echo "From: $PREV_STATUS"
        echo "To: $CURRENT_STATUS"
        
        # Wykryto eskalację, zamykamy skrypt
        exit 0
    fi
    
    # Aktualizujemy stary status i znowu sprawdzamy
    PREV_STATUS=$CURRENT_STATUS
    PREV_LEVEL=$CURRENT_LEVEL
done
