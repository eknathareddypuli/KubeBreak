#!/usr/bin/env bash
# KubeDrill lab pack: Inventory report: custom columns, sorted output and a jsonpath value (s221-inventory-report)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace inv --ignore-not-found

