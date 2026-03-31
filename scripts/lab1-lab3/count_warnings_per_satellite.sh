#!/bin/bash
warn1=$(grep WARN logs/sat-001.log | wc -l)
warn2=$(grep WARN logs/sat-002.log | wc -l)

echo "Ostrzeżenia sat-001: $warn1"
echo "Ostrzeżenia sat-002: $warn2"

if [ "$warn1" -gt "$warn2" ]; then
    echo "Sat-001 wygenerował więcej ostrzeżeń."
elif [ "$warn2" -gt "$warn1" ]; then
    echo "Sat-002 wygenerował więcej ostrzeżeń."
else
    echo "Oba satelity wygenerowały tyle samo ostrzeżeń."
fi

