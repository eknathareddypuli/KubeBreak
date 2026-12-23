#!/usr/bin/env bash
# KubeBreak lab pack: Rotated the Secret, nothing changed: env versus volume, and a newline (s272-secret-env-vs-volume)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Rotated the Secret, nothing changed: env versus volume, and a newline"
kubectl create namespace creds --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: creds


KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Secret
metadata:
  name: token
  namespace: creds
data:
  value: YWJjCg==

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: billing
  namespace: creds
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
        env:
        - name: API_TOKEN
          valueFrom:
            secretKeyRef: {name: token, key: value}

KUBEBREAK_EOF


kubectl config set-context --current --namespace=creds >/dev/null
echo "✔ Ready. Namespace: creds. Read README.md, fix the cluster, then run ./check.sh"
