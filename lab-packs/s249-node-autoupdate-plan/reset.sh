#!/usr/bin/env bash
# KubeBreak lab pack: Node auto-updates and a network setting: stage the rollout (s249-node-autoupdate-plan)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace ops --ignore-not-found

