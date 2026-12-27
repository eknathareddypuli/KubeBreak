#!/usr/bin/env bash
# KubeBreak lab pack: Chain: the CI account is forbidden to deploy (s287-chain-ci-forbidden)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Chain: the CI account is forbidden to deploy"
kubectl create namespace apps --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: ci

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: ServiceAccount
metadata:
  name: ci-bot
  namespace: ci

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: deployer
  namespace: ci
rules:
- apiGroups: ["apps"]
  resources: ["deployments"]
  verbs: ["create", "get", "list"]

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: deployer-binding
  namespace: ci
subjects:
- kind: ServiceAccount
  name: ci-bots
  namespace: ci
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: deployer

KUBEBREAK_EOF


kubectl config set-context --current --namespace=apps >/dev/null
echo "✔ Ready. Namespace: apps. Read README.md, fix the cluster, then run ./check.sh"
