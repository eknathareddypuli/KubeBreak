#!/usr/bin/env bash
# KubeBreak lab pack: Every pod NotReady at once: the probe checks a dependency (s257-readiness-downstream)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Every pod NotReady at once: the probe checks a dependency"
kubectl create namespace gate --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: gate


KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: gateway
  namespace: gate
spec:
  replicas: 3
  selector:
    matchLabels:
      app: gateway
  template:
    metadata:
      labels:
        app: gateway
    spec:
      containers:
      - name: nginx
        image: nginx:1.25
        readinessProbe:
          httpGet: {path: /db-health, port: 80}
          periodSeconds: 5
        livenessProbe:
          httpGet: {path: /db-health, port: 80}
          initialDelaySeconds: 1
          periodSeconds: 5

KUBEBREAK_EOF


kubectl config set-context --current --namespace=gate >/dev/null
echo "✔ Ready. Namespace: gate. Read README.md, fix the cluster, then run ./check.sh"
