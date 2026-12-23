#!/usr/bin/env bash
# KubeBreak lab pack: Speed run: five objects, no YAML file (s266-imperative-only)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Speed run: five objects, no YAML file"
kubectl create namespace speed --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: speed


KUBEBREAK_EOF


kubectl config set-context --current --namespace=speed >/dev/null
echo "✔ Ready. Namespace: speed. Read README.md, fix the cluster, then run ./check.sh"
