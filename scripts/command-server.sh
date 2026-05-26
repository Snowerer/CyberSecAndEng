#!/bin/sh
echo "Mission ORION command listener ready..."
mkdir -p /tmp
touch /tmp/mission-commands.log

# Odbierz tylko jedno połączenie, zapisz i wypluj na stdout dla Dockera
nc -l -p 6004 >> /tmp/mission-commands.log
tail -n 1 /tmp/mission-commands.log
