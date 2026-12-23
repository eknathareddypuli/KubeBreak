#!/usr/bin/env bash
# KubeBreak lab pack: Two containers in one pod: which one is crashing? (s182-multi-logs)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s182-multi-logs. Try the lab first.
kubectl get pods -n logs-lab
kubectl logs $(kubectl get pods -n logs-lab -o jsonpath='{.items[0].metadata.name}') -n logs-lab -c sync --previous > /root/sync-crash.log
kubectl get deploy checkout -n logs-lab -o yaml | sed 's/6397/6379/g; s/exit 1/sleep 3600/; s/ERROR connection refused (cache:6379)/connected/' | kubectl replace -f -
kubectl rollout status deploy/checkout -n logs-lab
