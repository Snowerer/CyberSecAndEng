#!/bin/bash
echo "================================="
echo "MISSION ORION INCIDENT SIMULATOR"
echo "================================="
echo "Scenario: Direct Network Log Injection Attack"
echo ""

NOW_NANO=$(date +%s%N)

echo "Sending network security incidents to Loki..."

curl -v -H "Content-Type: application/json" -XPOST "http://localhost:3100/loki/api/v1/push" -d '{
  "streams": [
    {
      "stream": {
        "job": "docker",
        "service": "command-service",
        "severity": "CRITICAL"
      },
      "values": [
        ["'"$NOW_NANO"'", "SECURITY ALERT: USER=intruder; ROLE=admin; CMD=SHUTDOWN; status=ATTEMPT_INJECTED"]
      ]
    }
  ]
}'

echo ""
echo "Direct attack injection completed."
echo "================================="
