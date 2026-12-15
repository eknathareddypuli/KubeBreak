#!/usr/bin/env bash
# KubeDrill lab pack: Helm upgrade without losing the values you set (s189-helm-reuse-values)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Helm upgrade without losing the values you set"
kubectl create namespace helm-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: helm-lab

KUBEDRILL_EOF
helm repo add kd https://charts.kubedrill.example
helm install shop kd/web -n helm-lab --set replicaCount=3 --set service.type=NodePort

kubectl config set-context --current --namespace=helm-lab >/dev/null
echo "✔ Ready. Namespace: helm-lab. Read README.md, fix the cluster, then run ./check.sh"
