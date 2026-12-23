#!/usr/bin/env bash
# KubeBreak lab pack: Manifests from the old cluster: removed API versions (s184-removed-apis)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s184-removed-apis. Try the lab first.
cat > /root/old/deploy.yaml <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: shop
  namespace: api-lab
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
      containers:
      - name: web
        image: nginx:1.25
EOF
kubectl apply -f /root/old/deploy.yaml
cat > /root/old/ingress.yaml <<'EOF'
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: shop
  namespace: api-lab
spec:
  rules:
  - host: shop.example.com
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: shop
            port:
              number: 80
EOF
kubectl apply -f /root/old/ingress.yaml
sed -i 's#batch/v1beta1#batch/v1#' /root/old/cronjob.yaml
kubectl apply -f /root/old/cronjob.yaml
