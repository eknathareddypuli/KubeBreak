#!/usr/bin/env bash
# KubeBreak lab pack: Chain: a rollout that fails three different ways (s285-chain-rollout)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace launch --ignore-not-found

