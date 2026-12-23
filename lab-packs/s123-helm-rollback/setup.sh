#!/usr/bin/env bash
# KubeBreak lab pack: Helm: roll back a bad upgrade, then upgrade safely (s123-helm-rollback)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Helm: roll back a bad upgrade, then upgrade safely"
kubectl create namespace shop-h --dry-run=client -o yaml | kubectl apply -f -

helm repo add kd https://charts.kubebreak.example
helm install shop kd/web -n shop-h --set replicaCount=2
helm upgrade shop kd/web -n shop-h --set replicaCount=2 --set image.tag=9.99

kubectl config set-context --current --namespace=shop-h >/dev/null
echo "✔ Ready. Namespace: shop-h. Read README.md, fix the cluster, then run ./check.sh"
