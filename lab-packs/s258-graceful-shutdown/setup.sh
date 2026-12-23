#!/usr/bin/env bash
# KubeBreak lab pack: Deploys drop requests: give pods time to drain (s258-graceful-shutdown)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Deploys drop requests: give pods time to drain"
kubectl create namespace ship --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: ship


KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
  namespace: ship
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
      terminationGracePeriodSeconds: 0
      containers:
      - name: api
        image: nginx:1.25

KUBEBREAK_EOF


kubectl config set-context --current --namespace=ship >/dev/null
echo "✔ Ready. Namespace: ship. Read README.md, fix the cluster, then run ./check.sh"
