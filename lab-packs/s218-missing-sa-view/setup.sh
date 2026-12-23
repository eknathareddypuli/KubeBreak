#!/usr/bin/env bash
# KubeBreak lab pack: Deployment has no pods: its ServiceAccount does not exist (s218-missing-sa-view)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Deployment has no pods: its ServiceAccount does not exist"
kubectl create namespace metrics --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: metrics

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: reporter
  namespace: metrics
spec:
  replicas: 2
  selector:
    matchLabels:
      app: reporter
  template:
    metadata:
      labels:
        app: reporter
    spec:
      serviceAccountName: metrics-reader
      containers:
      - name: reporter
        image: nginx:1.25

KUBEBREAK_EOF


kubectl config set-context --current --namespace=metrics >/dev/null
echo "✔ Ready. Namespace: metrics. Read README.md, fix the cluster, then run ./check.sh"
