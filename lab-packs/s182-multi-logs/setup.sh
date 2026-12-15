#!/usr/bin/env bash
# KubeDrill lab pack: Two containers in one pod: which one is crashing? (s182-multi-logs)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Two containers in one pod: which one is crashing?"
kubectl create namespace logs-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: logs-lab

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout
  namespace: logs-lab
spec:
  replicas: 2
  selector:
    matchLabels:
      app: checkout
  template:
    metadata:
      labels:
        app: checkout
    spec:
      containers:
      - name: web
        image: nginx:1.25
      - name: sync
        image: busybox:1.36
        command: ["sh", "-c", "echo 'sync: connecting to cache:6397'; echo 'sync: ERROR connection refused (cache:6397)'; exit 1"]

KUBEDRILL_EOF


kubectl config set-context --current --namespace=logs-lab >/dev/null
echo "✔ Ready. Namespace: logs-lab. Read README.md, fix the cluster, then run ./check.sh"
