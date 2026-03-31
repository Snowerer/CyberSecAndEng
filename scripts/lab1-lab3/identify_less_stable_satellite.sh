#!/bin/bash
err1=$(cat logs/sat-001.log | grep ERROR | wc -l)
err2=$(cat logs/sat-002.log | grep ERROR | wc -l)

if [ "$err1" -gt "$err2" ]; then
    echo "Mniej stabilny satelita to: sat-001"
elif [ "$err2" -gt "$err1" ]; then
    echo "Mniej stabilny satelita to: sat-002"
else
    echo "Oba satelity są tak samo stabilne."
fi
