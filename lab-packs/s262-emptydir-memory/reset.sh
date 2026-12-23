#!/usr/bin/env bash
# KubeBreak lab pack: A memory-backed emptyDir with no ceiling (s262-emptydir-memory)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace cache --ignore-not-found

