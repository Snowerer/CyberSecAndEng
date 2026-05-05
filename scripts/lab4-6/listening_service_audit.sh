#!/bin/bash
# Skrypt do audytu nasłuchujących usług (Zadanie 4 z laboratorium)

# Uruchamiamy ss: tcp, udp, listening, numeric, processes, bez nagłówka (H)
# Przekierowujemy ewentualne błędy braku uprawnień do /dev/null
OUTPUT=$(ss -tlunpH 2>/dev/null | while read -r line; do
    # 1. Wyciągnięcie i formatowanie protokołu (tcp/udp -> TCP/UDP)
    PROTO=$(echo "$line" | awk '{print toupper($1)}')
    
    # 2. Wyciągnięcie adresu lokalnego i portu (5. kolumna)
    ADDR_PORT=$(echo "$line" | awk '{print $5}')
    
    # 3. Wyciągnięcie nazwy procesu
    PROCESS=$(echo "$line" | grep -o 'users:(("[^"]*' | head -n 1 | cut -d'"' -f2)
    # Jeśli proces jest pusty (np. z braku uprawnień root), ustaw znak "-"
    [ -z "$PROCESS" ] && PROCESS="-"
    
    # 4. Wyciągnięcie PID procesu
    PID=$(echo "$line" | grep -o 'pid=[0-9]*' | head -n 1 | cut -d'=' -f2)
    [ -z "$PID" ] && PID="-"

    # Formatowanie wyświetlania zgodnie z instrukcją
    echo "LISTENING SERVICE: $PROTO $ADDR_PORT $PROCESS $PID"
done)

# Sprawdzamy czy coś wykryto i wyświetlamy podsumowanie
if [ -n "$OUTPUT" ]; then
    echo "$OUTPUT"
    COUNT=$(echo "$OUTPUT" | wc -l)
    echo "TOTAL LISTENING SERVICES: $COUNT"
else
    echo "NO LISTENING SERVICES DETECTED"
fi
