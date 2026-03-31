#!/bin/bash
echo "Podsumowanie poziomów logowania dla sat-001.log:"
cut -d ' ' -f3 logs/sat-001.log | sort | uniq -c
