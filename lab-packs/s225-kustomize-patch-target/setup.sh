#!/usr/bin/env bash
# KubeDrill lab pack: Kustomize: the patch builds without error and changes nothing (s225-kustomize-patch-target)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Kustomize: the patch builds without error and changes nothing"
kubectl create namespace kust-t --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: kust-t

KUBEDRILL_EOF

cat > '/root/app/base/kustomization.yaml' <<'KUBEDRILL_EOF'
resources:
- deployment.yaml

KUBEDRILL_EOF
cat > '/root/app/base/deployment.yaml' <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: webapp
spec:
  replicas: 1
  selector:
    matchLabels:
      app: webapp
  template:
    metadata:
      labels:
        app: webapp
    spec:
      containers:
      - name: web
        image: nginx:1.25

KUBEDRILL_EOF
cat > '/root/app/prod/kustomization.yaml' <<'KUBEDRILL_EOF'
resources:
- ../base
namespace: kust-t
patches:
- patch: |-
    apiVersion: apps/v1
    kind: Deployment
    metadata:
      name: web
    spec:
      replicas: 3
      template:
        metadata:
          labels:
            tier: frontend

KUBEDRILL_EOF
kubectl config set-context --current --namespace=kust-t >/dev/null
echo "✔ Ready. Namespace: kust-t. Read README.md, fix the cluster, then run ./check.sh"
