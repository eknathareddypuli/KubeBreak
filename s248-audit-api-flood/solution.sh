#!/usr/bin/env bash
# KubeDrill lab pack: Audit log hunt: who is flooding the API server? (s248-audit-api-flood)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s248-audit-api-flood. Try the lab first.
awk '{print $2}' $HOME/audit.log | sort | uniq -c | sort -rn
echo scraper > $HOME/offender.txt
kubectl set env deployment/scraper POLL_INTERVAL=60 -n metrics
