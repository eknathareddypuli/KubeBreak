#!/usr/bin/env bash
# KubeDrill lab pack: Adapter pattern: expose legacy logs to a collector (s187-adapter-sidecar)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace adapter-lab --ignore-not-found

