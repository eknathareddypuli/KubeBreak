#!/usr/bin/env bash
# KubeBreak lab pack: Static pods: fix it in the manifest, not with kubectl (s116-static-pod)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Static pods: fix it in the manifest, not with kubectl"
kubectl create namespace ops --dry-run=client -o yaml | kubectl apply -f -


cat > '/etc/kubernetes/manifests/log-agent.yaml' <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: log-agent
  namespace: ops
  labels:
    app: log-agent
spec:
  containers:
  - name: agent
    image: nginx:1.255

KUBEBREAK_EOF
cat > '/etc/kubernetes/manifests/legacy-cron.yaml' <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: legacy-cron
  namespace: ops
  labels:
    app: legacy-cron
spec:
  containers:
  - name: cron
    image: nginx:1.25

KUBEBREAK_EOF
kubectl config set-context --current --namespace=ops >/dev/null
echo "✔ Ready. Namespace: ops. Read README.md, fix the cluster, then run ./check.sh"
