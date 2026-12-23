#!/usr/bin/env bash
# KubeBreak lab pack: Service: keep client IPs and sticky sessions (s209-svc-traffic-policy)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Service: keep client IPs and sticky sessions"
kubectl create namespace edge-svc --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: edge-svc

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
  namespace: edge-svc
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
      - name: api
        image: nginx:1.25

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Service
metadata:
  name: api
  namespace: edge-svc
spec:
  selector:
    app: api
  ports:
  - port: 80
    targetPort: 80

KUBEBREAK_EOF

cat > '/root/api/svc.yaml' <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Service
metadata:
  name: api
  namespace: edge-svc
spec:
  type: ClusterIP
  externalTrafficPolicy: Local
  sessionAffinity: ClientIP
  sessionAffinityConfig:
    clientIP:
      timeoutSeconds: 3600
  selector:
    app: api
  ports:
  - port: 80
    targetPort: 80
    nodePort: 30090

KUBEBREAK_EOF
kubectl config set-context --current --namespace=edge-svc >/dev/null
echo "✔ Ready. Namespace: edge-svc. Read README.md, fix the cluster, then run ./check.sh"
