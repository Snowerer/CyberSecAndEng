#!/bin/bash
for file in ../logs/*.log; do
    filename=$(basename "$file")
    count=$(grep -c "ERROR" "$file")
    echo "$filename: $count"
done
