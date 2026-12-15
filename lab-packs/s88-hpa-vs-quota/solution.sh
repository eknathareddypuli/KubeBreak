#!/usr/bin/env bash
# KubeDrill lab pack: HPA wants 6 replicas, the quota allows 4 (s88-hpa-vs-quota)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s88-hpa-vs-quota. Try the lab first.
kubectl describe quota -n team
kubectl patch resourcequota team-budget -n team -p '{"spec":{"hard":{"pods":"12"}}}'
kubectl get pods -n team
