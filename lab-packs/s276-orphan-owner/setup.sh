#!/usr/bin/env bash
# KubeBreak lab pack: Pods return after delete: find the owner and retire the workload (s276-orphan-owner)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Pods return after delete: find the owner and retire the workload"
kubectl create namespace retire --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: retire


KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: old-api
  namespace: retire
spec:
  replicas: 2
  selector:
    matchLabels:
      app: old-api
  template:
    metadata:
      labels:
        app: old-api
    spec:
      containers:
      - name: api
        image: nginx:1.25

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Service
metadata:
  name: old-api
  namespace: retire
spec:
  selector: {app: old-api}
  ports:
  - {port: 80}

KUBEBREAK_EOF


kubectl config set-context --current --namespace=retire >/dev/null
echo "✔ Ready. Namespace: retire. Read README.md, fix the cluster, then run ./check.sh"
