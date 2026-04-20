#!/bin/bash
cat logs/*.log | grep INFO > reports/info_only.txt
