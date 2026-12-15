#!/usr/bin/env bash
# KubeDrill lab pack: Five warnings in the namespace: find the one that matters (s183-events-triage)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Five warnings in the namespace: find the one that matters"
kubectl create namespace events-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: events-lab

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: shop
  namespace: events-lab
spec:
  replicas: 2
  selector:
    matchLabels:
      app: shop
  template:
    metadata:
      labels:
        app: shop
    spec:
      volumes:
      - name: cfg
        configMap:
          name: shop-config
      containers:
      - name: web
        image: nginx:1.25
        volumeMounts:
        - name: cfg
          mountPath: /etc/shop

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Service
metadata:
  name: shop
  namespace: events-lab
spec:
  selector:
    app: shop
  ports:
  - port: 80

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: legacy-report
  namespace: events-lab
spec:
  replicas: 1
  selector:
    matchLabels:
      app: legacy-report
  template:
    metadata:
      labels:
        app: legacy-report
    spec:
      containers:
      - name: c
        image: nginx:1.255

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: metrics-agent-old
  namespace: events-lab
spec:
  replicas: 1
  selector:
    matchLabels:
      app: metrics-agent-old
  template:
    metadata:
      labels:
        app: metrics-agent-old
    spec:
      containers:
      - name: c
        image: busybox:1.36
        command: ["sh", "-c", "echo 'agent: starting'; exit 1"]

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: big-batch
  namespace: events-lab
spec:
  replicas: 1
  selector:
    matchLabels:
      app: big-batch
  template:
    metadata:
      labels:
        app: big-batch
    spec:
      nodeSelector:
        disk: nvme
      containers:
      - name: c
        image: nginx:1.25

KUBEDRILL_EOF


kubectl config set-context --current --namespace=events-lab >/dev/null
echo "✔ Ready. Namespace: events-lab. Read README.md, fix the cluster, then run ./check.sh"
