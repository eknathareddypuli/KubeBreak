#!/usr/bin/env bash
# KubeBreak lab pack: Helm: roll back a bad upgrade, then upgrade safely (s123-helm-rollback)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace shop-h --ignore-not-found

