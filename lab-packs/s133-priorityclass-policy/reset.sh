#!/usr/bin/env bash
# KubeDrill lab pack: PriorityClass: a missing class and a batch job that evicts (s133-priorityclass-policy)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace shop-p --ignore-not-found

