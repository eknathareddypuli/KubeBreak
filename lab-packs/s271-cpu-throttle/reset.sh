#!/usr/bin/env bash
# KubeBreak lab pack: Slow but not crashing: a CPU limit is throttling the API (s271-cpu-throttle)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace lat --ignore-not-found

