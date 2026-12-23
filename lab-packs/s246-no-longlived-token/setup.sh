#!/usr/bin/env bash
# KubeBreak lab pack: Replace a long-lived token Secret with a projected token (s246-no-longlived-token)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Replace a long-lived token Secret with a projected token"
kubectl create namespace ci --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: ci

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: deployer
  namespace: ci
spec:
  replicas: 1
  selector:
    matchLabels:
      app: deployer
  template:
    metadata:
      labels:
        app: deployer
    spec:
      volumes:
      - name: api-token
        secret:
          secretName: ci-token
      containers:
      - name: deployer
        image: nginx:1.25
        volumeMounts:
        - name: api-token
          mountPath: /var/run/secrets/ci

KUBEBREAK_EOF


kubectl config set-context --current --namespace=ci >/dev/null
echo "✔ Ready. Namespace: ci. Read README.md, fix the cluster, then run ./check.sh"
