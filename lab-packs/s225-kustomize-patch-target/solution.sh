#!/usr/bin/env bash
# KubeBreak lab pack: Kustomize: the patch builds without error and changes nothing (s225-kustomize-patch-target)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s225-kustomize-patch-target. Try the lab first.
kubectl kustomize /root/app/prod
sed -i 's/      name: web$/      name: webapp/' /root/app/prod/kustomization.yaml
kubectl apply -k /root/app/prod
kubectl get pods -n kust-t
