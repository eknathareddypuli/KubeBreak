#!/usr/bin/env bash
# KubeBreak lab pack: Adapter pattern: expose legacy logs to a collector (s187-adapter-sidecar)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Adapter pattern: expose legacy logs to a collector"
kubectl create namespace adapter-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: adapter-lab

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: legacy-app
  namespace: adapter-lab
spec:
  replicas: 1
  selector:
    matchLabels:
      app: legacy-app
  template:
    metadata:
      labels:
        app: legacy-app
    spec:
      volumes:
      - name: logs
        emptyDir: {}
      containers:
      - name: app
        image: nginx:1.25
        volumeMounts:
        - name: logs
          mountPath: /var/log/app

KUBEBREAK_EOF


kubectl config set-context --current --namespace=adapter-lab >/dev/null
echo "✔ Ready. Namespace: adapter-lab. Read README.md, fix the cluster, then run ./check.sh"
