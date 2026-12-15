#!/usr/bin/env bash
# KubeDrill lab pack: ErrImageNeverPull: the image is not on the node (s202-pull-policy-never)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: ErrImageNeverPull: the image is not on the node"
kubectl create namespace pull-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: pull-lab

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: reporter
  namespace: pull-lab
spec:
  replicas: 1
  selector:
    matchLabels:
      app: reporter
  template:
    metadata:
      labels:
        app: reporter
    spec:
      containers:
      - name: reporter
        image: reporter:2.0
        imagePullPolicy: Never

KUBEDRILL_EOF


kubectl config set-context --current --namespace=pull-lab >/dev/null
echo "✔ Ready. Namespace: pull-lab. Read README.md, fix the cluster, then run ./check.sh"
