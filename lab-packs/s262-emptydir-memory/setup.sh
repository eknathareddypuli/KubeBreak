#!/usr/bin/env bash
# KubeBreak lab pack: A memory-backed emptyDir with no ceiling (s262-emptydir-memory)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: A memory-backed emptyDir with no ceiling"
kubectl create namespace cache --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: cache


KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: scratch
  namespace: cache
spec:
  replicas: 1
  selector:
    matchLabels:
      app: scratch
  template:
    metadata:
      labels:
        app: scratch
    spec:
      volumes:
      - name: tmp
        emptyDir:
          medium: Memory
      containers:
      - name: app
        image: nginx:1.25
        volumeMounts:
        - {name: tmp, mountPath: /tmp/work}

KUBEBREAK_EOF


kubectl config set-context --current --namespace=cache >/dev/null
echo "✔ Ready. Namespace: cache. Read README.md, fix the cluster, then run ./check.sh"
