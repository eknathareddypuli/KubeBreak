#!/usr/bin/env bash
# KubeBreak lab pack: Works from one namespace, blocked from another: the label is missing (s274-netpol-namespace-label)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Works from one namespace, blocked from another: the label is missing"
kubectl create namespace api2 --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: api2


KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: web


KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: ops
  labels:
    team: web

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: from-web
  namespace: api2
spec:
  podSelector: {}
  policyTypes: [Ingress]
  ingress:
  - from:
    - namespaceSelector:
        matchLabels: {team: web}

KUBEBREAK_EOF


kubectl config set-context --current --namespace=api2 >/dev/null
echo "✔ Ready. Namespace: api2. Read README.md, fix the cluster, then run ./check.sh"
