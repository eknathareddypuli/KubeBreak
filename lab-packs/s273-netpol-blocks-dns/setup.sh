#!/usr/bin/env bash
# KubeBreak lab pack: Locked down and now nothing resolves: egress without DNS (s273-netpol-blocks-dns)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Locked down and now nothing resolves: egress without DNS"
kubectl create namespace dnsx --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: dnsx


KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: client-egress
  namespace: dnsx
spec:
  podSelector:
    matchLabels: {app: client}
  policyTypes: [Egress]
  egress:
  - to:
    - podSelector:
        matchLabels: {app: db}
    ports:
    - {protocol: TCP, port: 5432}

KUBEBREAK_EOF


kubectl config set-context --current --namespace=dnsx >/dev/null
echo "✔ Ready. Namespace: dnsx. Read README.md, fix the cluster, then run ./check.sh"
