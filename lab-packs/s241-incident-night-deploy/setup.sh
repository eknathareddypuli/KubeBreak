#!/usr/bin/env bash
# KubeBreak lab pack: Incident: the night deploy that stalled (s241-incident-night-deploy)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Incident: the night deploy that stalled"
kubectl create namespace night --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: night

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: ResourceQuota
metadata:
  name: pods-cap
  namespace: night
spec:
  hard:
    pods: "4"

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
  namespace: night
spec:
  replicas: 3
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
        image: nginx:1.24

KUBEBREAK_EOF
kubectl set image deployment/api api=nginx:1.99-bad -n night

kubectl config set-context --current --namespace=night >/dev/null
echo "✔ Ready. Namespace: night. Read README.md, fix the cluster, then run ./check.sh"
