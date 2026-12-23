#!/usr/bin/env bash
# KubeBreak lab pack: Pin the image, then forbid `:latest` for the namespace (s251-forbid-latest)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Pin the image, then forbid `:latest` for the namespace"
kubectl create namespace pin --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: pin

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: site
  namespace: pin
spec:
  replicas: 1
  selector:
    matchLabels:
      app: site
  template:
    metadata:
      labels:
        app: site
    spec:
      containers:
      - name: site
        image: nginx:latest

KUBEBREAK_EOF


kubectl config set-context --current --namespace=pin >/dev/null
echo "✔ Ready. Namespace: pin. Read README.md, fix the cluster, then run ./check.sh"
