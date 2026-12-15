#!/usr/bin/env bash
# KubeDrill lab pack: Read-only root filesystem: nginx crashes at start (s205-readonly-rootfs)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Read-only root filesystem: nginx crashes at start"
kubectl create namespace rofs-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: rofs-lab

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: site
  namespace: rofs-lab
spec:
  replicas: 2
  selector:
    matchLabels:
      app: site
  template:
    metadata:
      labels:
        app: site
    spec:
      containers:
      - name: site
        image: nginx:1.25
        securityContext:
          readOnlyRootFilesystem: true

KUBEDRILL_EOF


kubectl config set-context --current --namespace=rofs-lab >/dev/null
echo "✔ Ready. Namespace: rofs-lab. Read README.md, fix the cluster, then run ./check.sh"
