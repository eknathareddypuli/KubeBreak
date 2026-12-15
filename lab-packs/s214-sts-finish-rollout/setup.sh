#!/usr/bin/env bash
# KubeDrill lab pack: StatefulSet rollout "complete" but three pods are still on the old image (s214-sts-finish-rollout)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: StatefulSet rollout complete but three pods are still on the old image"
kubectl create namespace queue-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: queue-lab

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Service
metadata:
  name: queue
  namespace: queue-lab
spec:
  clusterIP: None
  selector:
    app: queue
  ports:
  - port: 80

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: queue
  namespace: queue-lab
spec:
  serviceName: queue
  replicas: 5
  updateStrategy:
    type: RollingUpdate
    rollingUpdate:
      partition: 3
  selector:
    matchLabels:
      app: queue
  template:
    metadata:
      labels:
        app: queue
    spec:
      containers:
      - name: queue
        image: nginx:1.25

KUBEDRILL_EOF
kubectl rollout status sts/queue -n queue-lab
kubectl set image sts/queue queue=nginx:1.27-alpine -n queue-lab
kubectl rollout status sts/queue -n queue-lab

kubectl config set-context --current --namespace=queue-lab >/dev/null
echo "✔ Ready. Namespace: queue-lab. Read README.md, fix the cluster, then run ./check.sh"
