#!/usr/bin/env bash
# KubeBreak lab pack: `kubectl explain` treasure hunt (s267-explain-hunt)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace default --ignore-not-found

