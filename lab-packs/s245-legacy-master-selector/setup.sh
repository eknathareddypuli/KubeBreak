#!/usr/bin/env bash
# KubeBreak lab pack: Legacy master label: Pending after a cluster rebuild (s245-legacy-master-selector)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Legacy master label: Pending after a cluster rebuild"
kubectl create namespace legacy --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: legacy

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: batch-runner
  namespace: legacy
spec:
  replicas: 1
  selector:
    matchLabels:
      app: batch-runner
  template:
    metadata:
      labels:
        app: batch-runner
    spec:
      nodeSelector:
        node-role.kubernetes.io/master: ""
      containers:
      - name: batch-runner
        image: nginx:1.25

KUBEBREAK_EOF


kubectl config set-context --current --namespace=legacy >/dev/null
echo "✔ Ready. Namespace: legacy. Read README.md, fix the cluster, then run ./check.sh"
