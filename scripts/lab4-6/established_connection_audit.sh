#!/bin/bash
# Skrypt do audytu ustanowionych połączeń TCP (Zadanie 5 z laboratorium)

# Uruchamiamy ss: tcp, numeric, processes, established, bez nagłówka
OUTPUT=$(ss -tnpH state established 2>/dev/null | while read -r line; do
    
    # 1. Wyciągnięcie adresu lokalnego (4. kolumna) i zdalnego (5. kolumna)
    LOCAL=$(echo "$line" | awk '{print $4}')
    REMOTE=$(echo "$line" | awk '{print $5}')
    
    # 2. Wyciągnięcie nazwy procesu
    PROCESS=$(echo "$line" | grep -o 'users:(("[^"]*' | head -n 1 | cut -d'"' -f2)
    [ -z "$PROCESS" ] && PROCESS="-"
    
    # 3. Wyciągnięcie PID procesu
    PID=$(echo "$line" | grep -o 'pid=[0-9]*' | head -n 1 | cut -d'=' -f2)
    [ -z "$PID" ] && PID="-"

    # 4. Formatowanie wyświetlania zgodnie z instrukcją
    echo "ESTABLISHED CONNECTION: $LOCAL -> $REMOTE $PROCESS $PID"
done)

# Sprawdzamy czy coś wykryto i wyświetlamy podsumowanie
if [ -n "$OUTPUT" ]; then
    echo "$OUTPUT"
    COUNT=$(echo "$OUTPUT" | wc -l)
    echo "TOTAL ESTABLISHED CONNECTIONS: $COUNT"
else
    echo "NO ESTABLISHED CONNECTIONS DETECTED"
fi
