#!/usr/bin/env bash
# KubeDrill lab pack: Inventory report: custom columns, sorted output and a jsonpath value (s221-inventory-report)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Inventory report: custom columns, sorted output and a jsonpath value"
kubectl create namespace inv --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: inv

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: api
  namespace: inv
spec:
  containers:
  - name: c
    image: nginx:1.25

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: worker
  namespace: inv
spec:
  containers:
  - name: c
    image: busybox:1.36
    command: ["sleep", "3600"]

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: cache
  namespace: inv
spec:
  containers:
  - name: c
    image: redis:7

KUBEDRILL_EOF


kubectl config set-context --current --namespace=inv >/dev/null
echo "✔ Ready. Namespace: inv. Read README.md, fix the cluster, then run ./check.sh"
