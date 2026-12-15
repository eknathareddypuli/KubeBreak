#!/usr/bin/env bash
# KubeDrill lab pack: ErrImageNeverPull: the image is not on the node (s202-pull-policy-never)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s202-pull-policy-never. Try the lab first.
kubectl get pods -n pull-lab
kubectl describe pods -n pull-lab
kubectl patch deploy reporter -n pull-lab -p '{"spec":{"template":{"spec":{"containers":[{"name":"reporter","imagePullPolicy":"IfNotPresent"}]}}}}'
kubectl rollout status deploy/reporter -n pull-lab
