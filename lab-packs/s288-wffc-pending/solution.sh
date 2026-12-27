#!/usr/bin/env bash
# KubeBreak lab pack: Storage: a claim that is Pending and not broken (s288-wffc-pending)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s288-wffc-pending. Try the lab first.
kubectl apply -f - <<EOF
apiVersion: v1
kind: Pod
metadata:
  name: reporter
  namespace: data
  labels:
    app: reporter
spec:
  containers:
  - name: reporter
    image: nginx:1.25
    volumeMounts:
    - name: d
      mountPath: /data
  volumes:
  - name: d
    persistentVolumeClaim:
      claimName: reports
EOF
