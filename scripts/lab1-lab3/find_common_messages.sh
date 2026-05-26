#!/bin/bash

echo "Wiadomości pojawiające się w wielu plikach:"
# awk '{$1=""; $2=""; print $0}' usuwa datę i godzinę z każdej linii
# sort | uniq -d znajduje zduplikowane linie
cat ../logs/*.log | awk '{$1=""; $2=""; print $0}' | sort | uniq -d
