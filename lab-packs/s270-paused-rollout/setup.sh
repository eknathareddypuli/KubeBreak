#!/usr/bin/env bash
# KubeBreak lab pack: The rollout nobody finished: paused, risky, no history (s270-paused-rollout)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: The rollout nobody finished: paused, risky, no history"
kubectl create namespace rel2 --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: rel2


KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: shop
  namespace: rel2
spec:
  replicas: 4
  paused: true
  revisionHistoryLimit: 0
  strategy:
    type: RollingUpdate
    rollingUpdate: {maxUnavailable: 100%, maxSurge: 25%}
  selector:
    matchLabels:
      app: shop
  template:
    metadata:
      labels:
        app: shop
    spec:
      containers:
      - name: shop
        image: nginx:1.25

KUBEBREAK_EOF


kubectl config set-context --current --namespace=rel2 >/dev/null
echo "✔ Ready. Namespace: rel2. Read README.md, fix the cluster, then run ./check.sh"
