#!/usr/bin/env bash
# KubeBreak lab pack: Pod refuses to start: runAsNonRoot with an image that runs as root (s219-runasnonroot)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Pod refuses to start: runAsNonRoot with an image that runs as root"
kubectl create namespace hardened --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: hardened

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
  namespace: hardened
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
      securityContext:
        runAsNonRoot: true
      containers:
      - name: web
        image: nginx:1.25

KUBEBREAK_EOF


kubectl config set-context --current --namespace=hardened >/dev/null
echo "✔ Ready. Namespace: hardened. Read README.md, fix the cluster, then run ./check.sh"
