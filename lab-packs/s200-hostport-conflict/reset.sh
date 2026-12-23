#!/usr/bin/env bash
# KubeBreak lab pack: hostPort: only two of four replicas can ever run (s200-hostport-conflict)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace edge-lab --ignore-not-found

