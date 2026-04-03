#!/bin/bash
if [ -z "$1" ]; then
    echo "Missing argument"
    exit 1
fi

REPORT="../reports/pattern_report.txt"
echo "PATTERN REPORT: $1" > $REPORT

for file in ../logs/*.log; do
    count=$(grep -c "$1" "$file")
    filename=$(basename "$file")
    echo "$filename: $count" >> $REPORT
done
