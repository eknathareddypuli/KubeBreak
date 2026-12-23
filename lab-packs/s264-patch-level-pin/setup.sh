#!/usr/bin/env bash
# KubeBreak lab pack: Floating tag: two nodes, two builds (s264-patch-level-pin)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Floating tag: two nodes, two builds"
kubectl create namespace tags --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: tags


KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: site
  namespace: tags
spec:
  replicas: 2
  selector:
    matchLabels:
      app: site
  template:
    metadata:
      labels:
        app: site
    spec:
      containers:
      - name: site
        image: nginx:stable
        imagePullPolicy: IfNotPresent

KUBEBREAK_EOF


kubectl config set-context --current --namespace=tags >/dev/null
echo "✔ Ready. Namespace: tags. Read README.md, fix the cluster, then run ./check.sh"
