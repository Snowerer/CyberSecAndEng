#!/bin/bash

PORT=6005
REPORT_DIR="../reports"
LOG_FILE="$REPORT_DIR/command_safety_gate.log"
STATE_FILE="$REPORT_DIR/processed_commands.db"
PENDING_FILE="$REPORT_DIR/pending_commands.db"

mkdir -p "$REPORT_DIR"
touch "$LOG_FILE"
touch "$STATE_FILE"
touch "$PENDING_FILE"

echo "=== SAFETY GATED COMMAND RECEIVER STARTED ==="
echo "Listening on 127.0.0.1:$PORT"
echo "Logging to $LOG_FILE"
echo ""

while true; do
    nc -l 127.0.0.1 "$PORT" | while IFS= read -r line; do
        TS=$(date -Iseconds)

        # Parsowanie danych
        USER=$(echo "$line" | grep -o 'USER=[^;]*' | cut -d= -f2)
        ROLE=$(echo "$line" | grep -o 'ROLE=[^;]*' | cut -d= -f2)
        CMD=$(echo "$line" | grep -o 'CMD=[^;]*' | cut -d= -f2)
        COMMAND_ID=$(echo "$line" | grep -o 'COMMAND_ID=[^;]*' | cut -d= -f2)
        TIMESTAMP=$(echo "$line" | grep -o 'TIMESTAMP=[^;]*' | cut -d= -f2)
        RECEIVED_AUTH=$(echo "$line" | grep -o 'AUTH=[^;]*' | cut -d= -f2)
        REQUEST_ID=$(echo "$line" | grep -o 'REQUEST_ID=[^;]*' | cut -d= -f2)

        echo "[RECEIVED $TS] USER=$USER ROLE=$ROLE CMD=$CMD COMMAND_ID=$COMMAND_ID"
        echo "[RECEIVED $TS] USER=$USER ROLE=$ROLE CMD=$CMD COMMAND_ID=$COMMAND_ID MSG_TS=$TIMESTAMP RAW=$line" >> "$LOG_FILE"

        # WERYFIKACJA BAZY UŻYTKOWNIKÓW I ROLI
        USER_DB="../credentials/user_db.txt"
        ENTRY=$(grep "^$USER:" "$USER_DB")

        if [ -z "$ENTRY" ]; then
            echo "[REJECTED] UNKNOWN USER: $USER"
            echo "[REJECTED] UNKNOWN USER: $USER RAW=$line" >> "$LOG_FILE"
            echo ""
            continue
        fi

        DB_ROLE=$(echo "$ENTRY" | cut -d: -f2)
        DB_TOKEN=$(echo "$ENTRY" | cut -d: -f3)

        if [ "$ROLE" != "$DB_ROLE" ]; then
            echo "[REJECTED] ROLE MISMATCH: USER=$USER DECLARED_ROLE=$ROLE EXPECTED_ROLE=$DB_ROLE"
            echo "[REJECTED] ROLE MISMATCH: USER=$USER RAW=$line" >> "$LOG_FILE"
            echo ""
            continue
        fi

        # WERYFIKACJA HMAC
        if [ -n "$REQUEST_ID" ]; then
            DATA="USER=$USER; ROLE=$ROLE; CMD=$CMD; REQUEST_ID=$REQUEST_ID; COMMAND_ID=$COMMAND_ID; TIMESTAMP=$TIMESTAMP"
        else
            DATA="USER=$USER; ROLE=$ROLE; CMD=$CMD; COMMAND_ID=$COMMAND_ID; TIMESTAMP=$TIMESTAMP"
        fi
        
        EXPECTED_AUTH=$(printf "%s" "$DATA" | openssl dgst -sha256 -hmac "$DB_TOKEN" | cut -d' ' -f2)

        if [ "$RECEIVED_AUTH" != "$EXPECTED_AUTH" ]; then
            echo "[REJECTED] INVALID AUTH: $USER"
            echo "[REJECTED] INVALID AUTH: $USER RAW=$line" >> "$LOG_FILE"
            echo ""
            continue
        fi

        # WERYFIKACJA POWTÓRZEŃ (REPLAY PROTECTION)
        if grep -q "^$COMMAND_ID$" "$STATE_FILE"; then
            echo "[REJECTED] REPLAY DETECTED: COMMAND_ID=$COMMAND_ID"
            echo "[REJECTED] REPLAY DETECTED: COMMAND_ID=$COMMAND_ID RAW=$line" >> "$LOG_FILE"
            echo ""
            continue
        fi

        echo "$COMMAND_ID" >> "$STATE_FILE"

        # WERYFIKACJA AUTORYZACJI (AUTHORIZATION)
        AUTHORIZED="no"

        if [ "$ROLE" = "admin" ]; then
            case "$CMD" in
                SET_MODE_NOMINAL|SET_MODE_SAFE|RESET|SHUTDOWN|CONFIRM)
                    AUTHORIZED="yes"
                    ;;
            esac
        elif [ "$ROLE" = "operator" ]; then
            case "$CMD" in
                SET_MODE_NOMINAL|SET_MODE_SAFE|CONFIRM)
                    AUTHORIZED="yes"
                    ;;
            esac
        fi

        if [ "$AUTHORIZED" != "yes" ]; then
            echo "[REJECTED $TS] UNAUTHORIZED USER=$USER ROLE=$ROLE CMD=$CMD"
            echo "[REJECTED $TS] UNAUTHORIZED USER=$USER ROLE=$ROLE CMD=$CMD RAW=$line" >> "$LOG_FILE"
            echo ""
            continue
        fi

        # --- SAFETY GATE (BRAMKA BEZPIECZEŃSTWA) ---
        
        # Jeśli to krytyczna komenda, odłóż ją i wygeneruj REQ_ID
        if [ "$CMD" = "RESET" ] || [ "$CMD" = "SHUTDOWN" ]; then
            REQ_ID="REQ-$(date +%Y%m%d%H%M%S)-$RANDOM"
            echo "$REQ_ID:$USER:$ROLE:$CMD" >> "$PENDING_FILE"
            echo "[PENDING] CRITICAL COMMAND REQUIRES CONFIRMATION REQUEST_ID=$REQ_ID"
            echo "[PENDING $TS] USER=$USER ROLE=$ROLE CMD=$CMD REQUEST_ID=$REQ_ID" >> "$LOG_FILE"
            echo ""
            continue
        fi

        # Jeśli to komenda CONFIRM, wykonaj właściwą logikę
        if [ "$CMD" = "CONFIRM" ]; then
            PENDING_ENTRY=$(grep "^$REQUEST_ID:" "$PENDING_FILE")
            
            if [ -z "$PENDING_ENTRY" ]; then
                echo "[REJECTED] UNKNOWN REQUEST_ID=$REQUEST_ID"
                echo "[REJECTED $TS] UNKNOWN REQUEST_ID=$REQUEST_ID RAW=$line" >> "$LOG_FILE"
                echo ""
                continue
            fi
            
            # Ekstrakcja danych z pliku oczekujących
            STORED_USER=$(echo "$PENDING_ENTRY" | cut -d: -f2)
            STORED_ROLE=$(echo "$PENDING_ENTRY" | cut -d: -f3)
            STORED_CMD=$(echo "$PENDING_ENTRY" | cut -d: -f4)
            
            # Weryfikacja czy potwierdza właściwa osoba
            if [ "$USER" != "$STORED_USER" ] || [ "$ROLE" != "$STORED_ROLE" ]; then
                echo "[REJECTED] CONFIRMATION ROLE MISMATCH"
                echo "[REJECTED $TS] CONFIRMATION ROLE MISMATCH RAW=$line" >> "$LOG_FILE"
                echo ""
                continue
            fi

            echo "[AUTHORIZED $TS] CONFIRMATION ACCEPTED FOR $STORED_CMD"
            
            # Usunięcie zrealizowanego żądania z pliku pending
            grep -v "^$REQUEST_ID:" "$PENDING_FILE" > "$PENDING_FILE.tmp" && mv "$PENDING_FILE.tmp" "$PENDING_FILE"
            
            # Podmiana wykonywanej komendy na odzyskaną
            CMD=$STORED_CMD
        else
            echo "[AUTHORIZED $TS] USER=$USER ROLE=$ROLE CMD=$CMD"
            echo "[AUTHORIZED $TS] USER=$USER ROLE=$ROLE CMD=$CMD COMMAND_ID=$COMMAND_ID RAW=$line" >> "$LOG_FILE"
        fi

        # WYKONANIE KOMENDY
        case "$CMD" in
            SET_MODE_NOMINAL)
                echo "[ACTION] Switching satellite mode to NOMINAL"
                echo "[ACTION $TS] SET_MODE_NOMINAL" >> "$LOG_FILE"
                ;;
            SET_MODE_SAFE)
                echo "[ACTION] Switching satellite mode to SAFE"
                echo "[ACTION $TS] SET_MODE_SAFE" >> "$LOG_FILE"
                ;;
            RESET)
                echo "[ACTION] Simulated satellite reset"
                echo "[ACTION $TS] RESET" >> "$LOG_FILE"
                ;;
            SHUTDOWN)
                echo "[ACTION] Simulated satellite shutdown"
                echo "[ACTION $TS] SHUTDOWN" >> "$LOG_FILE"
                ;;
            *)
                echo "[UNKNOWN COMMAND] $CMD"
                echo "[UNKNOWN $TS] RAW=$line" >> "$LOG_FILE"
                ;;
        esac

        echo ""
    done
done
