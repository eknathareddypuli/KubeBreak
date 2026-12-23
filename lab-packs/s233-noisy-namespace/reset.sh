#!/usr/bin/env bash
# KubeBreak lab pack: A noisy namespace: fix the one real fault, leave the rest alone (s233-noisy-namespace)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace depot --ignore-not-found

