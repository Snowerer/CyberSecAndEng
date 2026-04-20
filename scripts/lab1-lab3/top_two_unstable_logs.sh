#!/bin/bash
grep -c "ERROR" ../logs/*.log | sort -t: -k2 -nr | head -n 2
