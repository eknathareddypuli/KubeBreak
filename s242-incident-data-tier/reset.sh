#!/usr/bin/env bash
# KubeDrill lab pack: Incident: the reporting tier will not start (s242-incident-data-tier)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace reports --ignore-not-found

