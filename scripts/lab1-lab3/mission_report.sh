#!/bin/bash
REPORT="../reports/mission_report.txt"
FILES_COUNT=$(ls $1 | wc -l)
TOTAL=$(cat $1 | wc -l)
INFO_COUNT=$(grep -c "INFO" $1 | awk '{s+=$1} END {print s}')
WARN_COUNT=$(grep -c "WARN" $1 | awk '{s+=$1} END {print s}')
ERROR_COUNT=$(grep -c "ERROR" $1 | awk '{s+=$1} END {print s}')
WORST_FILE=$(grep -c "ERROR" $1 | sort -t: -k2 -nr | head -n 1 | cut -d: -f1)

echo "MISSION REPORT" > $REPORT
echo "Processed files: $FILES_COUNT" >> $REPORT
echo "Total entries: $TOTAL" >> $REPORT
echo "INFO: $INFO_COUNT" >> $REPORT
echo "WARN: $WARN_COUNT" >> $REPORT
echo "ERROR: $ERROR_COUNT" >> $REPORT
echo "Most unstable log: $(basename $WORST_FILE)" >> $REPORT
