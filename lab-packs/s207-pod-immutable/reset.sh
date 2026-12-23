#!/usr/bin/env bash
# KubeBreak lab pack: A bare Pod refuses the new CPU limit (s207-pod-immutable)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace podimm-lab --ignore-not-found

