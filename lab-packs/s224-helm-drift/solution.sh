#!/usr/bin/env bash
# KubeDrill lab pack: Helm release drift: someone scaled it with kubectl (s224-helm-drift)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s224-helm-drift. Try the lab first.
helm get values store -n store-h
helm upgrade store kd/web -n store-h --reuse-values --set replicaCount=3
kubectl get pods -n store-h
