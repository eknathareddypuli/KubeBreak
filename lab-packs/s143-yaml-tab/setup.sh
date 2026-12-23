#!/usr/bin/env bash
# KubeBreak lab pack: YAML repair: the tab character (s143-yaml-tab)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: YAML repair: the tab character"
kubectl create namespace yr-tab --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: yr-tab

KUBEBREAK_EOF

cat > "$HOME/tabby.yaml" <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: tabby
  namespace: yr-tab
spec:
  replicas: 2
  selector:
    matchLabels:
      app: tabby
  template:
    metadata:
      labels:
        app: tabby
    spec:
      containers:
	- name: c
	  image: nginx:1.25

KUBEBREAK_EOF
kubectl config set-context --current --namespace=yr-tab >/dev/null
echo "✔ Ready. Namespace: yr-tab. Read README.md, fix the cluster, then run ./check.sh"
