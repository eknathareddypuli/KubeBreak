#!/usr/bin/env bash
# KubeDrill lab pack: kubectl apply is refused: requests above limits (s201-requests-above-limits)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: kubectl apply is refused: requests above limits"
kubectl create namespace req-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: req-lab

KUBEDRILL_EOF

cat > '/root/shop/deploy.yaml' <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: shop
  namespace: req-lab
spec:
  replicas: 2
  selector:
    matchLabels:
      app: shop
  template:
    metadata:
      labels:
        app: shop
    spec:
      containers:
      - name: shop
        image: nginx:1.25
        resources:
          requests:
            cpu: 500m
            memory: 128Mi
          limits:
            cpu: 250m
            memory: 256Mi

KUBEDRILL_EOF
kubectl config set-context --current --namespace=req-lab >/dev/null
echo "✔ Ready. Namespace: req-lab. Read README.md, fix the cluster, then run ./check.sh"
