#!/usr/bin/env bash
# KubeBreak lab pack: Chain: reachable from one namespace, not from another (s286-chain-cross-ns)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace back --ignore-not-found

