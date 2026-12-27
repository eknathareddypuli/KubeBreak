#!/usr/bin/env bash
# KubeBreak lab pack: Storage: a claim that is Pending and not broken (s288-wffc-pending)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace data --ignore-not-found

