#!/usr/bin/env bash
# KubeBreak lab pack: Right-size requests from VPA-style recommendations (s87-rightsizing)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Right-size requests from VPA-style recommendations"
kubectl create namespace cost --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: cost

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: ConfigMap
metadata:
  name: vpa-recommendation
  namespace: cost
data:
  target.cpu: 85m
  target.memory: 140Mi
  upperBound.cpu: 200m
  upperBound.memory: 300Mi

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
  namespace: cost
spec:
  replicas: 3
  selector:
    matchLabels:
      app: api
  template:
    metadata:
      labels:
        app: api
    spec:
      containers:
      - name: app
        image: nginx:1.25
        resources:
          requests:
            cpu: "2"
            memory: 4Gi
          limits:
            cpu: "2"
            memory: 4Gi


KUBEBREAK_EOF


kubectl config set-context --current --namespace=cost >/dev/null
echo "✔ Ready. Namespace: cost. Read README.md, fix the cluster, then run ./check.sh"
