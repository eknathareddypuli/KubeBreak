#!/usr/bin/env bash
# KubeBreak lab pack: Storage: a claim with no class and no default (s289-no-default-class)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s289-no-default-class. Try the lab first.
kubectl patch sc standard -p '{"metadata":{"annotations":{"storageclass.kubernetes.io/is-default-class":"true"}}}'
kubectl get pvc,pod -n cache
