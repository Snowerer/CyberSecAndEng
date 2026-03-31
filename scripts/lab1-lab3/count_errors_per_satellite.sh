#!/bin/bash
echo "Błędy w sat-001.log:"
grep ERROR logs/sat-001.log | wc -l
echo "Błędy w sat-002.log:"
grep ERROR logs/sat-002.log | wc -l
