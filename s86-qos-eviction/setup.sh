#!/usr/bin/env bash
# KubeDrill lab pack: Memory pressure: who gets evicted first? (s86-qos-eviction)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Memory pressure: who gets evicted first?"
kubectl create namespace shop --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: shop

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
  namespace: shop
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
      nodeName: worker1
      containers:
      - name: app
        image: nginx:1.25


KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: batchjob
  namespace: shop
spec:
  replicas: 1
  selector:
    matchLabels:
      app: batchjob
  template:
    metadata:
      labels:
        app: batchjob
    spec:
      nodeName: worker1
      containers:
      - name: app
        image: nginx:1.25


KUBEDRILL_EOF


kubectl config set-context --current --namespace=shop >/dev/null
echo "✔ Ready. Namespace: shop. Read README.md, fix the cluster, then run ./check.sh"
