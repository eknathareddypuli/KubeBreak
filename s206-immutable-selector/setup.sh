#!/usr/bin/env bash
# KubeDrill lab pack: apply fails: the Deployment selector is immutable (s206-immutable-selector)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: apply fails: the Deployment selector is immutable"
kubectl create namespace sel-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: sel-lab

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
  namespace: sel-lab
spec:
  replicas: 2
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
        image: nginx:1.25

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Service
metadata:
  name: api
  namespace: sel-lab
spec:
  selector:
    app: api
  ports:
  - port: 80

KUBEDRILL_EOF

cat > '/root/api/deploy.yaml' <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
  namespace: sel-lab
spec:
  replicas: 2
  selector:
    matchLabels:
      app: api
      tier: backend
  template:
    metadata:
      labels:
        app: api
        tier: backend
    spec:
      containers:
      - name: api
        image: nginx:1.25

KUBEDRILL_EOF
kubectl config set-context --current --namespace=sel-lab >/dev/null
echo "✔ Ready. Namespace: sel-lab. Read README.md, fix the cluster, then run ./check.sh"
