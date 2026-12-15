#!/usr/bin/env bash
# KubeDrill lab pack: Two workers, one taint, one rule too strict: get everything running (s238-two-workers-four-rules)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace fleet --ignore-not-found

