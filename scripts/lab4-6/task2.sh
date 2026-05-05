#!/bin/bash
echo "Wystąpienia wzorca '$2' w pliku $1:"
grep -c "$2" "$1"
