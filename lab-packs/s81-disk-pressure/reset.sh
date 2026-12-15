#!/usr/bin/env bash
# KubeDrill lab pack: Node under disk pressure: pods being evicted (s81-disk-pressure)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace shop --ignore-not-found

