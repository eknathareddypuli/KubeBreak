#!/usr/bin/env bash
# KubeBreak lab pack: A PVC without a class stays Pending: no default StorageClass (s180-no-default-sc)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s180-no-default-sc. Try the lab first.
kubectl get sc
kubectl annotate sc standard storageclass.kubernetes.io/is-default-class=true
kubectl get pvc,pod -n sc-lab
