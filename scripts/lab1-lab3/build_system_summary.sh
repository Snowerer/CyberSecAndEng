#!/bin/bash
echo "Total log entries: $(cat logs/*.log | wc -l)" > reports/system_summary.txt
echo "Total ERROR events: $(cat logs/*.log | grep ERROR | wc -l)" >> reports/system_summary.txt
echo "Total WARN events: $(cat logs/*.log | grep WARN | wc -l)" >> reports/system_summary.txt
echo "Total INFO events: $(cat logs/*.log | grep INFO | wc -l)" >> reports/system_summary.txt
