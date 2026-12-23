#!/usr/bin/env bash
# KubeBreak lab pack: Pods return after delete: find the owner and retire the workload (s276-orphan-owner)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s276-orphan-owner. Try the lab first.
kubectl get pod -n retire -o jsonpath="{.items[0].metadata.ownerReferences[0].name}"
kubectl delete deployment old-api -n retire
