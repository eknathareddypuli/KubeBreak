#!/usr/bin/env bash
# KubeBreak lab pack: Linux: back up a folder with tar and restore one file (s280-linux-tar-backup)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace default --ignore-not-found

