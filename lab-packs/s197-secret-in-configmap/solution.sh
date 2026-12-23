#!/usr/bin/env bash
# KubeBreak lab pack: A password was committed in a ConfigMap (s197-secret-in-configmap)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s197-secret-in-configmap. Try the lab first.
kubectl patch cm app-config -n secret-lab --type=json -p '[{"op":"remove","path":"/data/DB_PASSWORD"}]'
kubectl create secret generic db-credentials -n secret-lab --from-literal=DB_PASSWORD=N3w-r0tated-pw
kubectl patch deploy api -n secret-lab --type=json -p '[{"op":"add","path":"/spec/template/spec/containers/0/env","value":[{"name":"DB_PASSWORD","valueFrom":{"secretKeyRef":{"name":"db-credentials","key":"DB_PASSWORD"}}}]}]'
kubectl rollout status deploy/api -n secret-lab
