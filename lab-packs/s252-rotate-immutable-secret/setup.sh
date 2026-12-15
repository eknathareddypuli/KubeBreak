#!/usr/bin/env bash
# KubeDrill lab pack: Rotate an immutable Secret by name (v1 → v2) (s252-rotate-immutable-secret)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Rotate an immutable Secret by name (v1 → v2)"
kubectl create namespace vault --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: vault

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Secret
metadata:
  name: db-v1
  namespace: vault
immutable: true
stringData:
  password: old-pass

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
  namespace: vault
spec:
  replicas: 1
  selector:
    matchLabels:
      app: api
  template:
    metadata:
      labels:
        app: api
    spec:
      containers:
      - name: api
        image: nginx:1.25
        env:
        - name: DB_PASSWORD
          valueFrom:
            secretKeyRef:
              name: db-v1
              key: password

KUBEDRILL_EOF


kubectl config set-context --current --namespace=vault >/dev/null
echo "✔ Ready. Namespace: vault. Read README.md, fix the cluster, then run ./check.sh"
