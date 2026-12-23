#!/usr/bin/env bash
# KubeBreak lab pack: Helm: install with a values file, then upgrade without losing it (s150-helm-values)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Helm: install with a values file, then upgrade without losing it"
kubectl create namespace store --dry-run=client -o yaml | kubectl apply -f -


cat > "$HOME/values-prod.yaml" <<'KUBEBREAK_EOF'
replicaCount: 3
service:
  type: NodePort

KUBEBREAK_EOF
kubectl config set-context --current --namespace=store >/dev/null
echo "✔ Ready. Namespace: store. Read README.md, fix the cluster, then run ./check.sh"
