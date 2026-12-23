#!/usr/bin/env bash
# KubeBreak lab pack: It came back: the autoscaler undoes the manual scale (s254-came-back-hpa)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: It came back: the autoscaler undoes the manual scale"
kubectl create namespace scale --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: scale

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
  namespace: scale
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
          requests:
            cpu: 100m

KUBEBREAK_EOF


kubectl config set-context --current --namespace=scale >/dev/null
echo "✔ Ready. Namespace: scale. Read README.md, fix the cluster, then run ./check.sh"
