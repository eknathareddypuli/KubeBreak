#!/usr/bin/env bash
# KubeBreak lab pack: kubectl apply is refused: requests above limits (s201-requests-above-limits)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s201-requests-above-limits. Try the lab first.
sed -i 's/cpu: 250m/cpu: 750m/' /root/shop/deploy.yaml
kubectl apply -f /root/shop/deploy.yaml
kubectl rollout status deploy/shop -n req-lab
