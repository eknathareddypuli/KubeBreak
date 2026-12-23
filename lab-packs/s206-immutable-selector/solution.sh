#!/usr/bin/env bash
# KubeBreak lab pack: apply fails: the Deployment selector is immutable (s206-immutable-selector)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s206-immutable-selector. Try the lab first.
kubectl delete deploy api -n sel-lab --cascade=orphan
kubectl apply -f /root/api/deploy.yaml
kubectl rollout status deploy/api -n sel-lab
kubectl get ep api -n sel-lab
