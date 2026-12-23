#!/usr/bin/env bash
# KubeBreak lab pack: Pods return after delete: find the owner and retire the workload (s276-orphan-owner)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace retire --ignore-not-found

