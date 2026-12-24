#!/usr/bin/env bash
# KubeBreak lab pack: Linux: shared folder, private key, runnable script (s279-linux-permissions)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace default --ignore-not-found

