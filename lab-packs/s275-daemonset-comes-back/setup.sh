#!/usr/bin/env bash
# KubeBreak lab pack: The agent pod comes back every time you delete it (s275-daemonset-comes-back)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: The agent pod comes back every time you delete it"
kubectl create namespace agents --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: agents


KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: DaemonSet
metadata:
  name: agent
  namespace: agents
spec:
  selector:
    matchLabels: {app: agent}
  template:
    metadata:
      labels: {app: agent}
    spec:
      containers:
      - name: agent
        image: nginx:1.25

KUBEBREAK_EOF


kubectl config set-context --current --namespace=agents >/dev/null
echo "✔ Ready. Namespace: agents. Read README.md, fix the cluster, then run ./check.sh"
