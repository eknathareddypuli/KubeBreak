#!/usr/bin/env bash
# KubeBreak lab pack: Storage: StatefulSet claims name a class that does not exist (s290-sts-missing-class)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s290-sts-missing-class. Try the lab first.
kubectl apply -f - <<EOF
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: fast
provisioner: rancher.io/local-path
volumeBindingMode: Immediate
reclaimPolicy: Delete
EOF
kubectl get pvc,pod -n db
