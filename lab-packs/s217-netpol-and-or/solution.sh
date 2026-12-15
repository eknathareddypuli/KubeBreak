#!/usr/bin/env bash
# KubeDrill lab pack: NetworkPolicy: two selectors in one peer, not two peers (s217-netpol-and-or)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s217-netpol-and-or. Try the lab first.
kubectl get netpol store-in -n vault -o yaml
kubectl apply -f - <<EOF
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: store-in
  namespace: vault
spec:
  podSelector:
    matchLabels:
      app: store
  policyTypes: [Ingress]
  ingress:
  - from:
    - namespaceSelector:
        matchLabels:
          team: ops
      podSelector:
        matchLabels:
          role: backup
    ports:
    - protocol: TCP
      port: 80
EOF
kubectl exec -n ops scratch -- wget -qO- -T 2 store.vault
