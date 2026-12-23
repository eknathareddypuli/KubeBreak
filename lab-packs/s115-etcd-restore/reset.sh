#!/usr/bin/env bash
# KubeBreak lab pack: Restore etcd from the right snapshot (s115-etcd-restore)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace ops --ignore-not-found

