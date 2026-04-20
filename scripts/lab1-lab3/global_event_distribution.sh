#!/bin/bash

echo "Globalne podsumowanie dystrybucji zdarzeń:"
# Wyciągamy konkretne słowa kluczowe (poziomy logów), sortujemy i zliczamy wystąpienia
cat ../logs/*.log | grep -oE "INFO|WARN|ERROR" | sort | uniq -c | sort -nr
