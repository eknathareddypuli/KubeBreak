#!/usr/bin/env bash
# KubeBreak lab pack: A password was committed in a ConfigMap (s197-secret-in-configmap)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace secret-lab --ignore-not-found

