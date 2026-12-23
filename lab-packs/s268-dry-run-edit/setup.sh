#!/usr/bin/env bash
# KubeBreak lab pack: Generate YAML, edit it, apply it (s268-dry-run-edit)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Generate YAML, edit it, apply it"
kubectl create namespace gen --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: gen


KUBEBREAK_EOF


kubectl config set-context --current --namespace=gen >/dev/null
echo "✔ Ready. Namespace: gen. Read README.md, fix the cluster, then run ./check.sh"
