#!/usr/bin/env bash
# KubeDrill lab pack: Helm release drift: someone scaled it with kubectl (s224-helm-drift)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Helm release drift: someone scaled it with kubectl"
kubectl create namespace store-h --dry-run=client -o yaml | kubectl apply -f -

helm repo add kd https://charts.kubedrill.example
helm install store kd/web -n store-h --create-namespace --set replicaCount=2 --set image.tag=1.26
kubectl scale deploy/store-web -n store-h --replicas=5

kubectl config set-context --current --namespace=store-h >/dev/null
echo "✔ Ready. Namespace: store-h. Read README.md, fix the cluster, then run ./check.sh"
