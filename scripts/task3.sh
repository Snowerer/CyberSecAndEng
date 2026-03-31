#!/bin/bash
if [ -z "$1" ]; then
    echo "Missing argument"
    exit 1
fi

if [ -z "$2" ]; then
    echo "Missing argument"
    exit 1
fi

echo "Wystąpienia wzorca '$2' w pliku $1:"
grep -c "$2" "$1"
