#!/usr/bin/env bash
# KubeBreak lab pack: Mixed five: small tasks, one clock (s269-exam-mixed-five)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Mixed five: small tasks, one clock"
kubectl create namespace mix --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: mix


KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: front
  namespace: mix
spec:
  replicas: 1
  selector:
    matchLabels:
      app: front
  template:
    metadata:
      labels:
        app: front
    spec:
      containers:
      - name: front
        image: nginx:1.25

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: back
  namespace: mix
spec:
  replicas: 1
  selector:
    matchLabels:
      app: back
  template:
    metadata:
      labels:
        app: back
    spec:
      containers:
      - name: back
        image: nginx:1.25

KUBEBREAK_EOF


kubectl config set-context --current --namespace=mix >/dev/null
echo "✔ Ready. Namespace: mix. Read README.md, fix the cluster, then run ./check.sh"
