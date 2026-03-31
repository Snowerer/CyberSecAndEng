#!/bin/bash

# Obliczanie zmiennych
total=$(cat logs/*.log | wc -l)
info_cnt=$(cat logs/*.log | grep INFO | wc -l)
warn_cnt=$(cat logs/*.log | grep WARN | wc -l)
error_cnt=$(cat logs/*.log | grep ERROR | wc -l)

err1=$(cat logs/sat-001.log | grep ERROR | wc -l)
err2=$(cat logs/sat-002.log | grep ERROR | wc -l)

if [ "$err1" -gt "$err2" ]; then
    less_stable="sat-001"
else
    less_stable="sat-002"
fi

# Zapisywanie dokładnie w wymaganym formacie
echo "ORION LOG SUMMARY" > reports/log_summary.txt
echo "Total log entries: $total" >> reports/log_summary.txt
echo "INFO events: $info_cnt" >> reports/log_summary.txt
echo "WARN events: $warn_cnt" >> reports/log_summary.txt
echo "ERROR events: $error_cnt" >> reports/log_summary.txt
echo "Less stable satellite: $less_stable" >> reports/log_summary.txt
