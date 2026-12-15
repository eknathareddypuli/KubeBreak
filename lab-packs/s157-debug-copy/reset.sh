#!/usr/bin/env bash
# KubeDrill lab pack: Debug a crashing pod with a copy, then fix the real cause (s157-debug-copy)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace dbgcopy --ignore-not-found

