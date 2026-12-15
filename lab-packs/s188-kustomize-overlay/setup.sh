#!/usr/bin/env bash
# KubeDrill lab pack: Kustomize: a prod overlay with a patch and a generated ConfigMap (s188-kustomize-overlay)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Kustomize: a prod overlay with a patch and a generated ConfigMap"
kubectl create namespace kust-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: kust-lab

KUBEDRILL_EOF

cat > '/root/app/base/kustomization.yaml' <<'KUBEDRILL_EOF'
resources:
- deployment.yaml
namespace: kust-lab

KUBEDRILL_EOF
cat > '/root/app/base/deployment.yaml' <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
spec:
  replicas: 1
  selector:
    matchLabels:
      app: web
  template:
    metadata:
      labels:
        app: web
    spec:
      containers:
      - name: web
        image: nginx:1.24
        envFrom:
        - configMapRef:
            name: settings

KUBEDRILL_EOF
kubectl config set-context --current --namespace=kust-lab >/dev/null
echo "✔ Ready. Namespace: kust-lab. Read README.md, fix the cluster, then run ./check.sh"
