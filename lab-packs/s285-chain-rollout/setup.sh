#!/usr/bin/env bash
# KubeBreak lab pack: Chain: a rollout that fails three different ways (s285-chain-rollout)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Chain: a rollout that fails three different ways"
kubectl create namespace launch --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: ConfigMap
metadata:
  name: api-config
  namespace: launch
data:
  MODE: prod

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
  namespace: launch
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
        image: nginx:1.25.99-typo
        env:
        - name: LOG_LEVEL
          valueFrom:
            configMapKeyRef:
              name: api-config
              key: LEVEL
        resources:
          requests:
            cpu: "64"

KUBEBREAK_EOF


kubectl config set-context --current --namespace=launch >/dev/null
echo "✔ Ready. Namespace: launch. Read README.md, fix the cluster, then run ./check.sh"
