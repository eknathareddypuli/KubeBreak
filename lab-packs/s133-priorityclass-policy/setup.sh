#!/usr/bin/env bash
# KubeBreak lab pack: PriorityClass: a missing class and a batch job that evicts (s133-priorityclass-policy)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: PriorityClass: a missing class and a batch job that evicts"
kubectl create namespace shop-p --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: shop-p

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata:
  name: low
value: 100
globalDefault: true

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata:
  name: report-prio
value: 50000

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: filler
  namespace: shop-p
spec:
  replicas: 6
  selector:
    matchLabels:
      app: filler
  template:
    metadata:
      labels:
        app: filler
    spec:
      containers:
      - name: filler
        image: nginx:1.25
        resources:
          requests:
            cpu: "1"
            memory: 32Mi

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout
  namespace: shop-p
spec:
  replicas: 2
  selector:
    matchLabels:
      app: checkout
  template:
    metadata:
      labels:
        app: checkout
    spec:
      priorityClassName: business-critical
      containers:
      - name: checkout
        image: nginx:1.25
        resources:
          requests:
            cpu: "1"
            memory: 32Mi

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nightly-report
  namespace: shop-p
spec:
  replicas: 1
  selector:
    matchLabels:
      app: nightly-report
  template:
    metadata:
      labels:
        app: nightly-report
    spec:
      priorityClassName: report-prio
      containers:
      - name: nightly-report
        image: nginx:1.25
        resources:
          requests:
            cpu: "1"
            memory: 32Mi

KUBEBREAK_EOF


kubectl config set-context --current --namespace=shop-p >/dev/null
echo "✔ Ready. Namespace: shop-p. Read README.md, fix the cluster, then run ./check.sh"
