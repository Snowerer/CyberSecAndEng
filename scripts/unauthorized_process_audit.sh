#!/bin/bash

# Definiujemy białą listę autoryzowanych procesów (oddzielone spacją)
# W razie potrzeby możesz tu dopisać inne normalne procesy z Twojego WSL
WHITELIST=" bash sleep init systemd "

AUTH_COUNT=0
UNAUTH_COUNT=0

# Pobieramy PID oraz comm (nazwę) i czytamy linia po linii
while read -r PID COMM; do
    
    # Sprawdzamy czy nazwa procesu ($COMM) znajduje się na białej liście
    if [[ " $WHITELIST " =~ " $COMM " ]]; then
        echo "AUTHORIZED PROCESS: $COMM (PID: $PID)"
        AUTH_COUNT=$((AUTH_COUNT + 1))
    else
        echo "UNAUTHORIZED PROCESS: $COMM (PID: $PID)"
        UNAUTH_COUNT=$((UNAUTH_COUNT + 1))
    fi

# Przekazujemy wynik polecenia ps bezpośrednio do naszej pętli
done < <(ps -eo pid,comm --no-headers)

# Wyświetlamy podsumowanie
echo "TOTAL AUTHORIZED: $AUTH_COUNT"
echo "TOTAL UNAUTHORIZED: $UNAUTH_COUNT"
