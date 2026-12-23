#!/usr/bin/env bash
# KubeBreak lab pack: Restore the one deleted object from last night's backup, not all of them (s236-selective-restore)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Restore the one deleted object from last night's backup, not all of them"
kubectl create namespace ledger --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: ledger

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: tester
  namespace: ledger
  labels:
    run: tester
spec:
  containers:
  - name: tester
    image: busybox:1.36
    command: ["sleep", "3600"]

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: ConfigMap
metadata:
  name: settings
  namespace: ledger
data:
  MODE: new

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Service
metadata:
  name: api
  namespace: ledger
spec:
  selector:
    app: api
  ports:
  - port: 80
    targetPort: 80

KUBEBREAK_EOF

cat > '/root/backup/ledger.yaml' <<'KUBEBREAK_EOF'
apiVersion: v1
kind: ConfigMap
metadata:
  name: settings
  namespace: ledger
data:
  MODE: old
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
  namespace: ledger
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
---
apiVersion: v1
kind: Service
metadata:
  name: api
  namespace: ledger
spec:
  selector:
    app: api
  ports:
  - port: 80
    targetPort: 80

KUBEBREAK_EOF
kubectl config set-context --current --namespace=ledger >/dev/null
echo "✔ Ready. Namespace: ledger. Read README.md, fix the cluster, then run ./check.sh"
