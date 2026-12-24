#!/usr/bin/env bash
# KubeBreak lab pack: Linux: answer questions from an access log (s281-linux-access-log)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace default --ignore-not-found

