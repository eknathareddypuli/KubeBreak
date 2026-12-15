#!/usr/bin/env bash
# KubeDrill lab pack: It came back: the autoscaler undoes the manual scale (s254-came-back-hpa)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace scale --ignore-not-found

