#!/usr/bin/env bash
# KubeDrill lab pack: Game day (CKS): four hardening gaps in one namespace (s228-gameday-cks)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Game day (CKS): four hardening gaps in one namespace"
kubectl create namespace ledger --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: ledger
  labels:
    pod-security.kubernetes.io/enforce: restricted

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: books
  namespace: ledger
spec:
  replicas: 1
  selector:
    matchLabels:
      app: books
  template:
    metadata:
      labels:
        app: books
    spec:
      containers:
      - name: books
        image: nginx:1.25

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: audit-job
  namespace: ledger
spec:
  replicas: 1
  selector:
    matchLabels:
      app: audit-job
  template:
    metadata:
      labels:
        app: audit-job
    spec:
      containers:
      - name: audit-job
        image: nginx:latest
        securityContext:
          allowPrivilegeEscalation: false
          capabilities:
            drop: ["ALL"]
          runAsNonRoot: true
          runAsUser: 10001
          seccompProfile:
            type: RuntimeDefault

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: default-admin
  namespace: ledger
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: admin
subjects:
- kind: ServiceAccount
  name: default
  namespace: ledger

KUBEDRILL_EOF


kubectl config set-context --current --namespace=ledger >/dev/null
echo "✔ Ready. Namespace: ledger. Read README.md, fix the cluster, then run ./check.sh"
