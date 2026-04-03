#!/bin/bash
cat logs/*.log | grep WARN | cut -d ' ' -f1,2 > reports/warn_timestamps.txt
