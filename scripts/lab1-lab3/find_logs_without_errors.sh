#!/bin/bash

echo "Logi niezawierające błędów (ERROR):"
grep -L "ERROR" ../logs/*.log
