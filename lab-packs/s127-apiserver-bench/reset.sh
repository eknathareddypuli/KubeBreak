#!/usr/bin/env bash
# KubeBreak lab pack: Fix the failed API-server checks from a CIS scan (s127-apiserver-bench)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace bench --ignore-not-found

