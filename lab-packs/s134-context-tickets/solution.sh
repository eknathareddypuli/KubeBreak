#!/usr/bin/env bash
# KubeBreak lab pack: Three tickets, three contexts: switch first, then act (s134-context-tickets)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s134-context-tickets. Try the lab first.
kubectl config use-context eu
kubectl scale deploy web --replicas=4
kubectl config use-context us
kubectl delete pod migrate
kubectl config use-context stg
kubectl create configmap flags --from-literal=FEATURE=on
kubectl config current-context
