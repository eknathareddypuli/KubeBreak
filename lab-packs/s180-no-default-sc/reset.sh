#!/usr/bin/env bash
# KubeBreak lab pack: A PVC without a class stays Pending: no default StorageClass (s180-no-default-sc)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace sc-lab --ignore-not-found

