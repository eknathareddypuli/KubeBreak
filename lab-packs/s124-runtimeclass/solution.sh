#!/usr/bin/env bash
# KubeBreak lab pack: Run untrusted code in a sandbox: RuntimeClass (s124-runtimeclass)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s124-runtimeclass. Try the lab first.
kubectl apply -f - <<'EOF'
apiVersion: node.k8s.io/v1
kind: RuntimeClass
metadata:
  name: gvisor
handler: runsc
EOF
kubectl get pods -n untrusted
kubectl patch deployment thumbnailer -n untrusted --type=merge -p '{"spec":{"template":{"spec":{"runtimeClassName":"gvisor"}}}}'
kubectl rollout status deployment/thumbnailer -n untrusted
