#!/usr/bin/env bash
# KubeBreak lab pack: Helm upgrade without losing the values you set (s189-helm-reuse-values)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace helm-lab --ignore-not-found

