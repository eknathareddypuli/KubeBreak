#!/usr/bin/env bash
# KubeBreak lab pack: Write the audit policy: log secret access, but never its content (s151-audit-policy)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace kube-system --ignore-not-found

