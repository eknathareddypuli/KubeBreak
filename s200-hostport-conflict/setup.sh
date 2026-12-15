#!/usr/bin/env bash
# KubeDrill lab pack: hostPort: only two of four replicas can ever run (s200-hostport-conflict)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: hostPort: only two of four replicas can ever run"
kubectl create namespace edge-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: edge-lab

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: edge
  namespace: edge-lab
spec:
  replicas: 4
  selector:
    matchLabels:
      app: edge
  template:
    metadata:
      labels:
        app: edge
    spec:
      containers:
      - name: web
        image: nginx:1.25
        ports:
        - containerPort: 80
          hostPort: 8080

KUBEDRILL_EOF


kubectl config set-context --current --namespace=edge-lab >/dev/null
echo "✔ Ready. Namespace: edge-lab. Read README.md, fix the cluster, then run ./check.sh"
