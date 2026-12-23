#!/usr/bin/env bash
# KubeBreak lab pack: Run untrusted code in a sandbox: RuntimeClass (s124-runtimeclass)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace untrusted --ignore-not-found

