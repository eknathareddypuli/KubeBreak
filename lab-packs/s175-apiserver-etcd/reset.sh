#!/usr/bin/env bash
# KubeBreak lab pack: kubectl says connection refused: the API server is down (s175-apiserver-etcd)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace apiserver-lab --ignore-not-found

