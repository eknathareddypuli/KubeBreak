#!/usr/bin/env bash
# KubeBreak lab pack: Deployment has no pods: its ServiceAccount does not exist (s218-missing-sa-view)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace metrics --ignore-not-found

