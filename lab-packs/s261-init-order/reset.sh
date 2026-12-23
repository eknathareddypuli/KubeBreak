#!/usr/bin/env bash
# KubeBreak lab pack: Two init containers in the wrong order (s261-init-order)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace boot --ignore-not-found

