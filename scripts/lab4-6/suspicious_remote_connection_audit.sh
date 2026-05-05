#!/bin/bash
# Skrypt do audytu podejrzanych połączeń zdalnych (Zadanie 6 z laboratorium)

# Uruchamiamy ss: tcp, numeric, processes, established, bez nagłówka
OUTPUT=$(ss -tnpH state established 2>/dev/null | while read -r line; do
    
    # Przy użyciu 'state established', adres zdalny (Peer) to zazwyczaj 4. kolumna
    REMOTE=$(echo "$line" | awk '{print $4}')
    
    # Wyodrębnienie IP i portu (odcinamy string po ostatnim dwukropku)
    REMOTE_IP=${REMOTE%:*}
    REMOTE_PORT=${REMOTE##*:}
    
    # Wyciągnięcie nazwy procesu i PID
    PROCESS=$(echo "$line" | grep -o 'users:(("[^"]*' | head -n 1 | cut -d'"' -f2)
    [ -z "$PROCESS" ] && PROCESS="-"
    
    PID=$(echo "$line" | grep -o 'pid=[0-9]*' | head -n 1 | cut -d'=' -f2)
    [ -z "$PID" ] && PID="-"

    # Reguła detekcji: podejrzane, jeśli adres zdalny nie jest pętlą zwrotną (local)
    # Sprawdzamy 127.0.0.1 oraz ::1 (i wersję z nawiasami dla IPv6)
    if [ "$REMOTE_IP" != "127.0.0.1" ] && [ "$REMOTE_IP" != "::1" ] && [ "$REMOTE_IP" != "[::1]" ] && [ -n "$REMOTE_IP" ]; then
        echo "SUSPICIOUS CONNECTION: $PROCESS $PID -> $REMOTE_IP:$REMOTE_PORT"
    fi
done)

# Sprawdzanie i wyświetlanie podsumowania
if [ -n "$OUTPUT" ]; then
    echo "$OUTPUT"
    COUNT=$(echo "$OUTPUT" | wc -l)
    echo "TOTAL SUSPICIOUS REMOTE CONNECTIONS: $COUNT"
else
    echo "NO SUSPICIOUS REMOTE CONNECTIONS DETECTED"
fi
