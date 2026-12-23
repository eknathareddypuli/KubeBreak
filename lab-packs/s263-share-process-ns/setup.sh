#!/usr/bin/env bash
# KubeBreak lab pack: Debug sidecar cannot see the app process (s263-share-process-ns)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Debug sidecar cannot see the app process"
kubectl create namespace dbg --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: dbg


KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
  namespace: dbg
spec:
  replicas: 1
  selector:
    matchLabels:
      app: web
  template:
    metadata:
      labels:
        app: web
    spec:
      containers:
      - name: nginx
        image: nginx:1.25
      - name: toolbox
        image: busybox:1.36
        command: ["sh", "-c", "sleep 3600"]

KUBEBREAK_EOF


kubectl config set-context --current --namespace=dbg >/dev/null
echo "✔ Ready. Namespace: dbg. Read README.md, fix the cluster, then run ./check.sh"
