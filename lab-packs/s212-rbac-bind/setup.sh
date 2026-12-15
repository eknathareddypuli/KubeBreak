#!/usr/bin/env bash
# KubeDrill lab pack: RBAC: a team lead may create bindings, but only for one role (s212-rbac-bind)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: RBAC: a team lead may create bindings, but only for one role"
kubectl create namespace rbac-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: rbac-lab

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: lead-role
rules:
- apiGroups: ["rbac.authorization.k8s.io"]
  resources: ["rolebindings"]
  verbs: ["get", "list", "create"]
- apiGroups: [""]
  resources: ["pods"]
  verbs: ["get", "list"]

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: lead
  namespace: rbac-lab
subjects:
- kind: User
  name: team-lead
  apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: ClusterRole
  name: lead-role
  apiGroup: rbac.authorization.k8s.io

KUBEDRILL_EOF


kubectl config set-context --current --namespace=rbac-lab >/dev/null
echo "✔ Ready. Namespace: rbac-lab. Read README.md, fix the cluster, then run ./check.sh"
