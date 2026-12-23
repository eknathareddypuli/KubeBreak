#!/usr/bin/env bash
# KubeBreak lab pack: The ConfigMap changed but the app still sees the old file (s265-subpath-no-update)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace conf --ignore-not-found

