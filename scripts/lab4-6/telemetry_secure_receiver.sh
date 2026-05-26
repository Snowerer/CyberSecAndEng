#!/bin/bash

PORT=5001
SECRET_KEY="orion-shared-secret"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# Ustawienie poprawnego katalogu reports zgodnie z instrukcją (piętro wyżej)
REPORT_DIR="$SCRIPT_DIR/../reports"
LOG_FILE="$REPORT_DIR/telemetry_secure.log"

mkdir -p "$REPORT_DIR"
touch "$LOG_FILE"

echo "=== SECURE TELEMETRY RECEIVER STARTED ==="
echo "Listening on port $PORT"
echo "Logging to $LOG_FILE"
echo ""

while true; do
    nc -l 127.0.0.1 "$PORT" | while IFS= read -r line; do
        TS=$(date -Iseconds)
        
        # Rozdzielenie wiadomości od sygnatury
        DATA=$(echo "$line" | sed 's/; SIGNATURE=.*//')
        RECEIVED_SIGNATURE=$(echo "$line" | sed 's/.*; SIGNATURE=//')
        
        # Obliczenie oczekiwanej sygnatury dla odebranych danych
        EXPECTED_SIGNATURE=$(printf "%s" "$DATA" | openssl dgst -sha256 -hmac "$SECRET_KEY" | cut -d ' ' -f2)
        
        # Weryfikacja podpisu
        if [ "$RECEIVED_SIGNATURE" = "$EXPECTED_SIGNATURE" ]; then
            echo "[ACCEPTED $TS] $DATA"
            echo "[ACCEPTED $TS] $DATA" >> "$LOG_FILE"
        else
            echo "[REJECTED $TS] INVALID SIGNATURE: $line"
            echo "[REJECTED $TS] INVALID SIGNATURE: $line" >> "$LOG_FILE"
        fi
    done
done
