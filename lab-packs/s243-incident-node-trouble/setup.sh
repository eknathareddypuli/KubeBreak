#!/usr/bin/env bash
# KubeDrill lab pack: Incident: work stopped landing after maintenance (s243-incident-node-trouble)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Incident: work stopped landing after maintenance"
kubectl create namespace jobs --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: jobs

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: batch
  namespace: jobs
spec:
  replicas: 3
  selector:
    matchLabels:
      app: batch
  template:
    metadata:
      labels:
        app: batch
    spec:
      nodeSelector:
        pool: batch
      containers:
      - name: batch
        image: nginx:1.25

KUBEDRILL_EOF
kubectl cordon worker2
kubectl taint nodes worker2 maintenance=true:NoSchedule

kubectl config set-context --current --namespace=jobs >/dev/null
echo "✔ Ready. Namespace: jobs. Read README.md, fix the cluster, then run ./check.sh"
