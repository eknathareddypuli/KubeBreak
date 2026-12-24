#!/usr/bin/env bash
# KubeBreak lab pack: Linux: find the log files and count the errors (s278-linux-find-logs)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace default --ignore-not-found

