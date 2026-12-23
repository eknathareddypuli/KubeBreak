#!/usr/bin/env bash
# KubeBreak lab pack: Rotate an immutable Secret by name (v1 → v2) (s252-rotate-immutable-secret)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace vault --ignore-not-found

