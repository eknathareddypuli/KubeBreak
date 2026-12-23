#!/usr/bin/env bash
# KubeBreak lab pack: StatefulSet: one broken pod blocks the other two (s208-sts-parallel)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s208-sts-parallel. Try the lab first.
kubectl get pods -n sts-lab
kubectl delete sts cache -n sts-lab --cascade=orphan
sed -i 's#redis:badtag#redis:7-alpine#' /root/cache/sts.yaml
kubectl apply -f /root/cache/sts.yaml
kubectl delete pod cache-0 -n sts-lab
kubectl get pods -n sts-lab
