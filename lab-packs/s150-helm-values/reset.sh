#!/usr/bin/env bash
# KubeBreak lab pack: Helm: install with a values file, then upgrade without losing it (s150-helm-values)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace store --ignore-not-found

