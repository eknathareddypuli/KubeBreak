#!/usr/bin/env bash
# KubeBreak lab pack: Kustomize: a prod overlay with a patch and a generated ConfigMap (s188-kustomize-overlay)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace kust-lab --ignore-not-found

