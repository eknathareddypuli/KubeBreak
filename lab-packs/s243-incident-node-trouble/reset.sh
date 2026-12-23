#!/usr/bin/env bash
# KubeBreak lab pack: Incident: work stopped landing after maintenance (s243-incident-node-trouble)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace jobs --ignore-not-found

