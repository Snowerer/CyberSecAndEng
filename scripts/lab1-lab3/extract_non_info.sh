#!/bin/bash

echo "Wydobywanie zdarzeń nieinformacyjnych (bez INFO)..."
# Wyświetlenie tych zdarzeń na ekran (lub opcjonalnie zapisanie do pliku raportu)
grep -v "INFO" ../logs/*.log > ../reports/non_info_events.txt
echo "Zdarzenia zapisano do pliku reports/non_info_events.txt"

# Zliczanie
count=$(grep -v "INFO" ../logs/*.log | wc -l)
echo "Całkowita liczba takich zdarzeń: $count"
