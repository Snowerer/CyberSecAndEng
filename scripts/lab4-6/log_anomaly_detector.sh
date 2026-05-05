#!/bin/bash

# Pobieramy próg błędów z pierwszego parametru
ERROR_THRESHOLD=$1

# Sprawdzamy, czy użytkownik podał parametr
if [ -z "$ERROR_THRESHOLD" ]; then
    echo "Usage: ./log_anomaly_detector.sh <ERROR_THRESHOLD>"
    exit 1
fi

echo "Processing log files..."

MAX_ERRORS=-1
MOST_UNSTABLE_LOG=""

# Pętla przechodząca przez wszystkie pliki .log w katalogu ../logs/
for log_file in ../logs/*.log; do
    
    # Wyciągamy samą nazwę pliku (bez ścieżki) dla ładniejszego wyglądu
    base_name=$(basename "$log_file")
    
    # Zliczamy wystąpienia słowa ERROR w danym pliku
    error_count=$(grep -c "ERROR" "$log_file")
    
    echo "$base_name: $error_count ERROR entries"
    
    # Sprawdzamy, czy liczba błędów przekracza próg
    if [ "$error_count" -gt "$ERROR_THRESHOLD" ]; then
        echo "ALERT: log anomaly detected in $base_name"
    fi
    
    # Aktualizujemy informacje o najbardziej niestabilnym logu
    if [ "$error_count" -gt "$MAX_ERRORS" ]; then
        MAX_ERRORS=$error_count
        MOST_UNSTABLE_LOG=$base_name
    fi

done

# Wyświetlamy podsumowanie
if [ "$MAX_ERRORS" -ge 0 ]; then
    echo "Most unstable log file: $MOST_UNSTABLE_LOG ($MAX_ERRORS ERROR entries)"
fi
