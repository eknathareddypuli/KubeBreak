#!/usr/bin/env bash
# KubeBreak lab pack: Debug a crashing pod with a copy, then fix the real cause (s157-debug-copy)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Debug a crashing pod with a copy, then fix the real cause"
kubectl create namespace dbgcopy --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: dbgcopy

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: billing
  namespace: dbgcopy
  annotations:
    kubebreak/original: "yes"
spec:
  replicas: 1
  selector:
    matchLabels:
      app: billing
  template:
    metadata:
      labels:
        app: billing
    spec:
      containers:
      - name: app
        image: nginx:1.25
        command: ["sh", "-c", "echo maintenance leftover: exiting; exit 3"]

KUBEBREAK_EOF


kubectl config set-context --current --namespace=dbgcopy >/dev/null
echo "✔ Ready. Namespace: dbgcopy. Read README.md, fix the cluster, then run ./check.sh"
