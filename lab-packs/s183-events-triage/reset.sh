#!/usr/bin/env bash
# KubeBreak lab pack: Five warnings in the namespace: find the one that matters (s183-events-triage)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace events-lab --ignore-not-found

