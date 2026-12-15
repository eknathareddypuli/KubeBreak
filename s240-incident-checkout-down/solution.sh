#!/usr/bin/env bash
# KubeDrill lab pack: Incident: checkout is down (three faults) (s240-incident-checkout-down)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s240-incident-checkout-down. Try the lab first.
kubectl get pods -n store
kubectl set image deploy/checkout checkout=nginx:1.25 -n store
kubectl get endpoints checkout -n store
kubectl patch svc checkout -n store -p '{"spec":{"selector":{"app":"checkout"}}}'
kubectl apply -f - <<EOF
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: lockdown
  namespace: store
spec:
  podSelector:
    matchLabels:
      app: checkout
  policyTypes: [Ingress]
  ingress:
  - from:
    - podSelector:
        matchLabels:
          role: web
    ports:
    - protocol: TCP
      port: 80
EOF
kubectl exec -n store web -- wget -qO- -T 2 checkout
