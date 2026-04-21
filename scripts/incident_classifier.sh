#!/bin/bash

# Pobieramy progi z parametrów
CPU_THRESHOLD=$1
ERROR_THRESHOLD=$2

# Sprawdzamy, czy podano parametry, jeśli nie - wyświetlamy instrukcję
if [ -z "$CPU_THRESHOLD" ] || [ -z "$ERROR_THRESHOLD" ]; then
    echo "Usage: ./incident_classifier.sh <CPU_THRESHOLD> <ERROR_THRESHOLD>"
    exit 1
fi

INDICATORS=0

# Wskaźnik 1: Wysokie zużycie CPU
HIGH_CPU=$(ps -eo %cpu --no-headers | awk -v thresh="$CPU_THRESHOLD" '$1 > thresh {count++} END {print count+0}')
if [ "$HIGH_CPU" -gt 0 ]; then
    INDICATORS=$((INDICATORS + 1))
fi

# Wskaźnik 2: Nieautoryzowane procesy 
# Używamy wzorca regex, żeby wyłapać ucięte nazwy i procesy systemowe WSL (np. Relay(286))
WHITELIST_PATTERN="bash|sleep|init|systemd|cron|dbus|rsyslog|agetty|unattended|SessionLeader|Relay|login|pam|runtime|incident|ps|awk|grep|tail|head"

UNAUTH_FOUND=0
while read -r comm; do
    # =~ oznacza dopasowanie do wzorca (jeśli nazwa zawiera któreś z powyższych słów, jest ignorowana)
    if [[ ! "$comm" =~ $WHITELIST_PATTERN ]]; then
        UNAUTH_FOUND=1
        break # Wystarczy znaleźć jeden, żeby podnieść flagę
    fi
done < <(ps -eo comm --no-headers)

if [ "$UNAUTH_FOUND" -eq 1 ]; then
    INDICATORS=$((INDICATORS + 1))
fi

# Wskaźnik 3: Anomalie w logach
LOG_ANOMALY=0
for log_file in ../logs/*.log; do
    if [ -f "$log_file" ]; then
        err_count=$(grep -c "ERROR" "$log_file")
        if [ "$err_count" -gt "$ERROR_THRESHOLD" ]; then
            LOG_ANOMALY=1
            break # Wystarczy jeden plik przekraczający próg
        fi
    fi
done

if [ "$LOG_ANOMALY" -eq 1 ]; then
    INDICATORS=$((INDICATORS + 1))
fi

# Ocena końcowa na podstawie liczby wskaźników
if [ "$INDICATORS" -eq 0 ]; then
    echo "NORMAL"
elif [ "$INDICATORS" -eq 1 ]; then
    echo "WARNING"
else
    echo "CRITICAL"
fi
