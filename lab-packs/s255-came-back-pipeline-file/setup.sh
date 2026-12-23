#!/usr/bin/env bash
# KubeBreak lab pack: It came back: the pipeline re-applies the stale manifest (s255-came-back-pipeline-file)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: It came back: the pipeline re-applies the stale manifest"
kubectl create namespace pipe --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: pipe

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: orders
  namespace: pipe
spec:
  replicas: 2
  selector:
    matchLabels:
      app: orders
  template:
    metadata:
      labels:
        app: orders
    spec:
      containers:
      - name: orders
        image: nginx:1.255

KUBEBREAK_EOF

mkdir -p "$HOME/manifests"
cat > "$HOME/manifests/orders.yaml" <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: orders
  namespace: pipe
spec:
  replicas: 2
  selector:
    matchLabels:
      app: orders
  template:
    metadata:
      labels:
        app: orders
    spec:
      containers:
      - name: orders
        image: nginx:1.255

KUBEBREAK_EOF
kubectl config set-context --current --namespace=pipe >/dev/null
echo "✔ Ready. Namespace: pipe. Read README.md, fix the cluster, then run ./check.sh"
