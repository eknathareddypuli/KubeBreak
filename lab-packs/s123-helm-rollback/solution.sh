#!/usr/bin/env bash
# KubeBreak lab pack: Helm: roll back a bad upgrade, then upgrade safely (s123-helm-rollback)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s123-helm-rollback. Try the lab first.
helm history shop -n shop-h
helm rollback shop 1 -n shop-h
helm upgrade shop kd/web -n shop-h --reuse-values --set image.tag=1.26
kubectl get pods -n shop-h
