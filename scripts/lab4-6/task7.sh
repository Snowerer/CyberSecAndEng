#!/bin/bash
if [ -z "$1" ]; then
    echo "Missing argument. Użycie: ./task7.sh '../logs/*.log'"
    exit 1
fi

REPORT="../reports/task7_report.txt"

total=$(cat $1 | wc -l)
info_count=$(cat $1 | grep -c "INFO")
warn_count=$(cat $1 | grep -c "WARN")
error_count=$(cat $1 | grep -c "ERROR")

echo "DYNAMIC LOG REPORT" > "$REPORT"
echo "Total entries: $total" >> "$REPORT"
echo "INFO: $info_count" >> "$REPORT"
echo "WARN: $warn_count" >> "$REPORT"
echo "ERROR: $error_count" >> "$REPORT"

echo "Raport wygenerowano pomyślnie w: $REPORT"
