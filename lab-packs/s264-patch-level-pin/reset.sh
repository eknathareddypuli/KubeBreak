#!/usr/bin/env bash
# KubeBreak lab pack: Floating tag: two nodes, two builds (s264-patch-level-pin)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace tags --ignore-not-found

