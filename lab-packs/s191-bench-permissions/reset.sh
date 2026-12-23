#!/usr/bin/env bash
# KubeBreak lab pack: kube-bench FAILs: fix file permissions and ownership (s191-bench-permissions)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace default --ignore-not-found

