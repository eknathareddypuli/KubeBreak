#!/usr/bin/env bash
# KubeDrill lab pack: Two containers in one pod: which one is crashing? (s182-multi-logs)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace logs-lab --ignore-not-found

