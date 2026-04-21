#!/bin/bash

count_info() {
    cat ../logs/*.log | grep -c "INFO"
}

count_warn() {
    cat ../logs/*.log | grep -c "WARN"
}

count_error() {
    cat ../logs/*.log | grep -c "ERROR"
}

echo "Analiza wszystkich logów misji:"
echo "Liczba INFO: $(count_info)"
echo "Liczba WARN: $(count_warn)"
echo "Liczba ERROR: $(count_error)"
