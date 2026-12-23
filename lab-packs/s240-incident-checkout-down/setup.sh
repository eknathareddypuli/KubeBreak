#!/usr/bin/env bash
# KubeBreak lab pack: Incident: checkout is down (three faults) (s240-incident-checkout-down)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Incident: checkout is down (three faults)"
kubectl create namespace store --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: store

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout
  namespace: store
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
      containers:
      - name: checkout
        image: nginx:1.255

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Service
metadata:
  name: checkout
  namespace: store
spec:
  selector:
    app: chekout
  ports:
  - port: 80
    targetPort: 80

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: lockdown
  namespace: store
spec:
  podSelector:
    matchLabels:
      app: checkout
  policyTypes: [Ingress]

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: web
  namespace: store
  labels:
    role: web
spec:
  containers:
  - name: web
    image: busybox:1.36
    command: ["sleep", "3600"]

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: intruder
  namespace: store
  labels:
    role: intruder
spec:
  containers:
  - name: intruder
    image: busybox:1.36
    command: ["sleep", "3600"]

KUBEBREAK_EOF


kubectl config set-context --current --namespace=store >/dev/null
echo "✔ Ready. Namespace: store. Read README.md, fix the cluster, then run ./check.sh"
