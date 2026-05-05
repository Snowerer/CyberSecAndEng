#!/bin/bash
# $1 to pierwszy argument przekazany do skryptu
echo "Liczba linii w pliku $1:"
wc -l < "$1"
