#!/bin/bash

highest_rate=0
worst_sat=""

for file in ../logs/*.log; do
    total=$(wc -l < "$file")
    errors=$(grep -c "ERROR" "$file")
    
    if [ "$total" -gt 0 ]; then
        # Obliczanie wskaźnika błędów za pomocą awk
        rate=$(awk -v err="$errors" -v tot="$total" 'BEGIN { print err/tot }')
        echo "$file: Wskaźnik błędów = $rate"
        
        # Sprawdzanie, czy obecny wskaźnik jest najwyższy
        is_higher=$(awk -v r="$rate" -v h="$highest_rate" 'BEGIN { print (r > h) ? 1 : 0 }')
        if [ "$is_higher" -eq 1 ]; then
            highest_rate=$rate
            worst_sat=$file
        fi
    fi
done

echo "---"
echo "Satelita z najwyższym wskaźnikiem błędów: $worst_sat ($highest_rate)"
