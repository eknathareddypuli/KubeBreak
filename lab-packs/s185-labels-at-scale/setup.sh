#!/usr/bin/env bash
# KubeDrill lab pack: Label, annotate and select at scale (s185-labels-at-scale)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Label, annotate and select at scale"
kubectl create namespace lbl-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: lbl-lab

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: prod-1
  namespace: lbl-lab
  labels:
    env: prod
    legacy: "true"
spec:
  containers:
  - name: c
    image: nginx:1.25

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: prod-2
  namespace: lbl-lab
  labels:
    env: prod
    legacy: "true"
spec:
  containers:
  - name: c
    image: nginx:1.25

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: prod-3
  namespace: lbl-lab
  labels:
    env: prod
    legacy: "true"
spec:
  containers:
  - name: c
    image: nginx:1.25

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: prod-4
  namespace: lbl-lab
  labels:
    env: prod
    legacy: "true"
spec:
  containers:
  - name: c
    image: nginx:1.25

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: dev-1
  namespace: lbl-lab
  labels:
    env: dev
    legacy: "true"
spec:
  containers:
  - name: c
    image: nginx:1.25

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: dev-2
  namespace: lbl-lab
  labels:
    env: dev
    legacy: "true"
spec:
  containers:
  - name: c
    image: nginx:1.25

KUBEDRILL_EOF


kubectl config set-context --current --namespace=lbl-lab >/dev/null
echo "✔ Ready. Namespace: lbl-lab. Read README.md, fix the cluster, then run ./check.sh"
