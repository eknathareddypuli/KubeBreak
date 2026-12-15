#!/usr/bin/env bash
# KubeDrill lab pack: Keep the data: Retain, Released and re-bind a PV (s244-pv-retain-released)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace ledger --ignore-not-found

