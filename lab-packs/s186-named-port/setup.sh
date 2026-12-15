#!/usr/bin/env bash
# KubeDrill lab pack: Service targetPort by name: no endpoints (s186-named-port)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Service targetPort by name: no endpoints"
kubectl create namespace port-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: port-lab

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
  namespace: port-lab
spec:
  replicas: 2
  selector:
    matchLabels:
      app: api
  template:
    metadata:
      labels:
        app: api
    spec:
      containers:
      - name: c
        image: nginx:1.25
        ports:
        - name: web
          containerPort: 80

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Service
metadata:
  name: api
  namespace: port-lab
spec:
  selector:
    app: api
  ports:
  - port: 80
    targetPort: http

KUBEDRILL_EOF


kubectl config set-context --current --namespace=port-lab >/dev/null
echo "✔ Ready. Namespace: port-lab. Read README.md, fix the cluster, then run ./check.sh"
