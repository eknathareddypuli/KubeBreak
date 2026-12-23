#!/usr/bin/env bash
# KubeBreak lab pack: `kubectl top` says "Metrics API not available" (s179-metrics-server)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace kube-system --ignore-not-found

