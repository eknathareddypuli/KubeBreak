#!/usr/bin/env bash
# KubeBreak lab pack: Namespace stuck in Terminating (s69-stuck-terminating)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Namespace stuck in Terminating"
kubectl create namespace legacy --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: legacy

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: keep

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: ConfigMap
metadata:
  name: stuck
  namespace: legacy
  finalizers:
  - example.com/cleanup
data:
  a: "1"

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: safe
  namespace: keep
spec:
  replicas: 1
  selector:
    matchLabels:
      app: safe
  template:
    metadata:
      labels:
        app: safe
    spec:
      containers:
      - name: safe
        image: nginx:1.25

KUBEBREAK_EOF
kubectl delete ns legacy

kubectl config set-context --current --namespace=legacy >/dev/null
echo "✔ Ready. Namespace: legacy. Read README.md, fix the cluster, then run ./check.sh"
