#!/bin/bash
if [ -z "$1" ]; then
    echo "Missing argument: search pattern"
    exit 1
fi

echo "Całkowita liczba wystąpień '$1' we wszystkich logach:"
cat ../logs/*.log | grep -c "$1"
