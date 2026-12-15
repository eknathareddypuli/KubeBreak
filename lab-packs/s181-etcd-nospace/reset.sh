#!/usr/bin/env bash
# KubeDrill lab pack: Writes fail with "database space exceeded" (s181-etcd-nospace)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace etcd-lab --ignore-not-found

