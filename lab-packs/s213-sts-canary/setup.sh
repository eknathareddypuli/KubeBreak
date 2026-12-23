#!/usr/bin/env bash
# KubeBreak lab pack: StatefulSet canary: update only the last pod (s213-sts-canary)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: StatefulSet canary: update only the last pod"
kubectl create namespace canary-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: canary-lab

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Service
metadata:
  name: web
  namespace: canary-lab
spec:
  clusterIP: None
  selector:
    app: web
  ports:
  - port: 80

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: web
  namespace: canary-lab
spec:
  serviceName: web
  replicas: 4
  selector:
    matchLabels:
      app: web
  template:
    metadata:
      labels:
        app: web
    spec:
      containers:
      - name: web
        image: nginx:1.25

KUBEBREAK_EOF


kubectl config set-context --current --namespace=canary-lab >/dev/null
echo "✔ Ready. Namespace: canary-lab. Read README.md, fix the cluster, then run ./check.sh"
