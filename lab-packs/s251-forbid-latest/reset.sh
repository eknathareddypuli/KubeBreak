#!/usr/bin/env bash
# KubeBreak lab pack: Pin the image, then forbid `:latest` for the namespace (s251-forbid-latest)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace pin --ignore-not-found

