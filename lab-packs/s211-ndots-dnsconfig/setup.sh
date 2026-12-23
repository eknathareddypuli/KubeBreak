#!/usr/bin/env bash
# KubeBreak lab pack: DNS: every external lookup tries five search domains first (s211-ndots-dnsconfig)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: DNS: every external lookup tries five search domains first"
kubectl create namespace dns-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: dns-lab

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: fetcher
  namespace: dns-lab
spec:
  replicas: 2
  selector:
    matchLabels:
      app: fetcher
  template:
    metadata:
      labels:
        app: fetcher
    spec:
      dnsPolicy: ClusterFirst
      containers:
      - name: fetcher
        image: busybox:1.36
        command: ["sleep", "3600"]

KUBEBREAK_EOF


kubectl config set-context --current --namespace=dns-lab >/dev/null
echo "✔ Ready. Namespace: dns-lab. Read README.md, fix the cluster, then run ./check.sh"
