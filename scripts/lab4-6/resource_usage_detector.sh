#!/bin/bash

# Zapisujemy parametry przekazane do skryptu
CPU_THRESHOLD=$1
MEM_THRESHOLD=$2

# Sprawdzamy, czy użytkownik podał oba parametry
if [ -z "$CPU_THRESHOLD" ] || [ -z "$MEM_THRESHOLD" ]; then
    echo "Uzycie: ./resource_usage_detector.sh <CPU_THRESHOLD> <MEM_THRESHOLD>"
    exit 1
fi

# Wyciągamy dane i przekazujemy do awk w celu porównania z limitami
ps -eo pid,comm,%cpu,%mem --no-headers | awk -v cpu_t="$CPU_THRESHOLD" -v mem_t="$MEM_THRESHOLD" '{
    # $1 = PID, $2 = comm (nazwa), $3 = %cpu, $4 = %mem
    
    if ($3 > cpu_t) {
        printf "WARNING: suspicious CPU usage: %s (PID: %s)\n", $2, $1
    }
    
    if ($4 > mem_t) {
        printf "WARNING: suspicious memory usage: %s (PID: %s)\n", $2, $1
    }
}'
