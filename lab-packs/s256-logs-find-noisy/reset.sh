#!/usr/bin/env bash
# KubeBreak lab pack: Four workers, one is flooding its log: find it and quiet it (s256-logs-find-noisy)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace fleet --ignore-not-found

