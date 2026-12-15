#!/usr/bin/env bash
# KubeDrill lab pack: kube-proxy crash-loops after a config change (s176-kube-proxy-mode)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace kube-system --ignore-not-found

