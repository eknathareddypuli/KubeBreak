#!/usr/bin/env bash
# KubeBreak lab pack: The rollout nobody finished: paused, risky, no history (s270-paused-rollout)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace rel2 --ignore-not-found

