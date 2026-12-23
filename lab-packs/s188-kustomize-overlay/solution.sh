#!/usr/bin/env bash
# KubeBreak lab pack: Kustomize: a prod overlay with a patch and a generated ConfigMap (s188-kustomize-overlay)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s188-kustomize-overlay. Try the lab first.
mkdir -p /root/app/prod
cat > /root/app/prod/kustomization.yaml <<'EOF'
resources:
- ../base
namespace: kust-lab
namePrefix: prod-
replicas:
- name: web
  count: 3
images:
- name: nginx
  newTag: "1.25"
patches:
- patch: |-
    apiVersion: apps/v1
    kind: Deployment
    metadata:
      name: web
    spec:
      template:
        metadata:
          labels:
            tier: frontend
configMapGenerator:
- name: settings
  literals:
  - MODE=production
EOF
kubectl kustomize /root/app/prod
kubectl apply -k /root/app/prod
kubectl rollout status deploy/prod-web -n kust-lab
