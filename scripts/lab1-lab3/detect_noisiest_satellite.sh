#!/bin/bash
grep -Ec "WARN|ERROR" ../logs/*.log | sort -t: -k2 -nr | head -n 1
