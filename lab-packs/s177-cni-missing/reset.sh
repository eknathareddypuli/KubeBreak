#!/usr/bin/env bash
# KubeDrill lab pack: Every new pod is stuck in ContainerCreating (s177-cni-missing)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace cni-lab --ignore-not-found

