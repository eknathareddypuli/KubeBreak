#!/usr/bin/env bash
# KubeBreak lab pack: Migrate an Ingress to the Gateway API (s226-ingress-to-gateway)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s226-ingress-to-gateway. Try the lab first.
kubectl get ingress site -n mig -o yaml
kubectl apply -f - <<EOF
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata:
  name: edge
  namespace: mig
spec:
  gatewayClassName: nginx
  listeners:
  - name: http
    port: 80
    protocol: HTTP
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: site
  namespace: mig
spec:
  parentRefs:
  - name: edge
  hostnames: ["site.example.com"]
  rules:
  - matches:
    - path:
        type: PathPrefix
        value: /shop
    backendRefs:
    - name: shop
      port: 80
  - matches:
    - path:
        type: PathPrefix
        value: /
    backendRefs:
    - name: landing
      port: 80
EOF
kubectl delete ingress site -n mig
