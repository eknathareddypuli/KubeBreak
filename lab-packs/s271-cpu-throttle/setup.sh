#!/usr/bin/env bash
# KubeBreak lab pack: Slow but not crashing: a CPU limit is throttling the API (s271-cpu-throttle)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Slow but not crashing: a CPU limit is throttling the API"
kubectl create namespace lat --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: lat


KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
  namespace: lat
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
      - name: api
        image: nginx:1.25
        resources:
          requests: {cpu: 50m, memory: 128Mi}
          limits: {cpu: 50m, memory: 256Mi}

KUBEBREAK_EOF


kubectl config set-context --current --namespace=lat >/dev/null
echo "✔ Ready. Namespace: lat. Read README.md, fix the cluster, then run ./check.sh"
