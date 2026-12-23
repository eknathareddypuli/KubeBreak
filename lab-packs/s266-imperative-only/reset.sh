#!/usr/bin/env bash
# KubeBreak lab pack: Speed run: five objects, no YAML file (s266-imperative-only)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace speed --ignore-not-found

