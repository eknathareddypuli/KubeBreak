#!/usr/bin/env bash
# KubeBreak lab pack: Runtime alert: who spawned a shell in production? (s126-runtime-alert)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace prod-r --ignore-not-found

