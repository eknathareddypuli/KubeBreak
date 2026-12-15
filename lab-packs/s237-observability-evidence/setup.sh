#!/usr/bin/env bash
# KubeDrill lab pack: Observability: read the sidecar, keep the evidence, then fix the probes (s237-observability-evidence)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Observability: read the sidecar, keep the evidence, then fix the probes"
kubectl create namespace obs --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: obs

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: orders
  namespace: obs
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
      - name: app
        image: nginx:1.25
        readinessProbe:
          httpGet:
            path: /ready
            port: 80
          periodSeconds: 5
      - name: audit
        image: busybox:1.36
        command: ["sh", "-c", "echo 'audit: GET / 200'; echo 'audit: GET /ready 404'; sleep 3600"]

KUBEDRILL_EOF


kubectl config set-context --current --namespace=obs >/dev/null
echo "✔ Ready. Namespace: obs. Read README.md, fix the cluster, then run ./check.sh"
