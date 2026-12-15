#!/usr/bin/env bash
# KubeDrill lab pack: Five warnings in the namespace: find the one that matters (s183-events-triage)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s183-events-triage. Try the lab first.
kubectl get pods -n events-lab
kubectl events -n events-lab --types=Warning
kubectl events -n events-lab --for pod/$(kubectl get pods -n events-lab -l app=shop -o jsonpath='{.items[0].metadata.name}')
echo shop-config > /root/culprit.txt
kubectl create configmap shop-config -n events-lab --from-literal=app.conf=ok
kubectl get pods -n events-lab -l app=shop
