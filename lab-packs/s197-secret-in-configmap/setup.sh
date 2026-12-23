#!/usr/bin/env bash
# KubeBreak lab pack: A password was committed in a ConfigMap (s197-secret-in-configmap)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: A password was committed in a ConfigMap"
kubectl create namespace secret-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: secret-lab

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: ConfigMap
metadata:
  name: app-config
  namespace: secret-lab
data:
  LOG_LEVEL: info
  DB_HOST: db.secret-lab.svc
  DB_PASSWORD: hunter2

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
  namespace: secret-lab
spec:
  replicas: 1
  selector:
    matchLabels:
      app: api
  template:
    metadata:
      labels:
        app: api
    spec:
      containers:
      - name: c
        image: nginx:1.25
        envFrom:
        - configMapRef:
            name: app-config

KUBEBREAK_EOF


kubectl config set-context --current --namespace=secret-lab >/dev/null
echo "✔ Ready. Namespace: secret-lab. Read README.md, fix the cluster, then run ./check.sh"
