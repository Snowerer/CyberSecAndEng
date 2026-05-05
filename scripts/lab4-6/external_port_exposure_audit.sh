#!/bin/bash
# Skrypt do weryfikacji zewnętrznych portów

# Zgodnie z instrukcją, bezpieczne porty (whitelist) to: 1, 5000, 6000 [cite: 121]
EXPECTED_PORTS=(1 5000 6000)

# Uruchamiamy nmap bez DNS (-n), skanujemy TCP (-sT). [cite: 120]
# Używamy grep i cut, aby wyciągnąć same numery otwartych portów z wyników.
DETECTED_PORTS=$(nmap -n -Pn -sT 127.0.0.1 | grep ^[0-9] | cut -d '/' -f 1)

UNEXPECTED_COUNT=0

# Pętla sprawdzająca każdy wykryty port [cite: 122]
for PORT in $DETECTED_PORTS; do
    IS_EXPECTED=false
    
    # Sprawdzamy czy wykryty port znajduje się na naszej białej liście
    for EXPECTED in "${EXPECTED_PORTS[@]}"; do
        if [ "$PORT" == "$EXPECTED" ]; then
            IS_EXPECTED=true
            break
        fi
    done

    # Jeśli portu nie ma na liście, wyświetlamy go [cite: 123, 124]
    if [ "$IS_EXPECTED" = false ]; then
        echo "EXPOSED PORT: $PORT"
        ((UNEXPECTED_COUNT++))
    fi
done

# Wyświetlamy podsumowanie [cite: 126]
if [ "$UNEXPECTED_COUNT" -eq 0 ]; then
    echo "NO UNEXPECTED EXPOSED PORTS" # [cite: 128]
else
    echo "TOTAL UNEXPECTED EXPOSED PORTS: $UNEXPECTED_COUNT"
fi
