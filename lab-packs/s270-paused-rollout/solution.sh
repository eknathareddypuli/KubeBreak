#!/usr/bin/env bash
# KubeBreak lab pack: The rollout nobody finished: paused, risky, no history (s270-paused-rollout)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s270-paused-rollout. Try the lab first.
kubectl patch deploy shop -n rel2 -p '{"spec":{"revisionHistoryLimit":5,"strategy":{"rollingUpdate":{"maxUnavailable":"25%","maxSurge":"25%"}}}}'
kubectl rollout resume deployment/shop -n rel2
