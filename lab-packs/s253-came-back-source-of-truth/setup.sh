#!/usr/bin/env bash
# KubeBreak lab pack: It came back: the release job re-applies the bad image (s253-came-back-source-of-truth)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: It came back: the release job re-applies the bad image"
kubectl create namespace rel --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: rel

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: orders
  namespace: rel
spec:
  replicas: 2
  selector:
    matchLabels:
      app: orders
  template:
    metadata:
      labels:
        app: orders
    spec:
      containers:
      - name: orders
        image: nginx:1.255

KUBEBREAK_EOF


kubectl config set-context --current --namespace=rel >/dev/null
echo "✔ Ready. Namespace: rel. Read README.md, fix the cluster, then run ./check.sh"
