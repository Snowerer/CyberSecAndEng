#!/bin/sh
echo "Mission ORION telemetry service starting..." [cite: 1350]
COUNTER=0 [cite: 1351]
while true [cite: 1352]
do
  echo "$(date) INFO telemetry packet received id=$COUNTER" [cite: 1354]
  COUNTER=$((COUNTER+1)) [cite: 1355]
  sleep 2 [cite: 1356]
done [cite: 1357]
