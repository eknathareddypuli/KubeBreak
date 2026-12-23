#!/usr/bin/env bash
# KubeBreak lab pack: Debug a crashing pod with a copy, then fix the real cause (s157-debug-copy)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s157-debug-copy. Try the lab first.
kubectl get pods -n dbgcopy
kubectl debug $(kubectl get pods -n dbgcopy -o name | head -1) -n dbgcopy --copy-to=billing-debug --container=app -- sleep 3600
kubectl patch deployment billing -n dbgcopy --type=json -p '[{"op":"remove","path":"/spec/template/spec/containers/0/command"}]'
kubectl delete pod billing-debug -n dbgcopy
