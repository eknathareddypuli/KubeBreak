#!/usr/bin/env bash
# KubeDrill lab pack: Delete the staging job — not the production one (s90-wrong-context)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Delete the staging job — not the production one"
kubectl create namespace default --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: staging-app

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: prod-app

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: batch-import
  namespace: staging-app
spec:
  replicas: 1
  selector:
    matchLabels:
      app: batch-import
  template:
    metadata:
      labels:
        app: batch-import
    spec:
      containers:
      - name: app
        image: nginx:1.25


KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: batch-import
  namespace: prod-app
spec:
  replicas: 2
  selector:
    matchLabels:
      app: batch-import
  template:
    metadata:
      labels:
        app: batch-import
    spec:
      containers:
      - name: app
        image: nginx:1.25


KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
  namespace: prod-app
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
      - name: app
        image: nginx:1.25


KUBEDRILL_EOF


kubectl config set-context --current --namespace=default >/dev/null
echo "✔ Ready. Namespace: default. Read README.md, fix the cluster, then run ./check.sh"
