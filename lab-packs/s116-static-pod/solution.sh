#!/usr/bin/env bash
# KubeDrill lab pack: Static pods: fix it in the manifest, not with kubectl (s116-static-pod)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s116-static-pod. Try the lab first.
ls /etc/kubernetes/manifests
cat > /etc/kubernetes/manifests/log-agent.yaml <<'EOF'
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
    image: nginx:1.25
    resources:
      limits:
        memory: 64Mi
EOF
rm /etc/kubernetes/manifests/legacy-cron.yaml
kubectl get pods -n ops
