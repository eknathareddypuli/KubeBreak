#!/usr/bin/env bash
# KubeBreak lab pack: apply fails: the Deployment selector is immutable (s206-immutable-selector)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace sel-lab --ignore-not-found

