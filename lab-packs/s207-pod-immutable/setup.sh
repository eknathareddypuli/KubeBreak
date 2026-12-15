#!/usr/bin/env bash
# KubeDrill lab pack: A bare Pod refuses the new CPU limit (s207-pod-immutable)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: A bare Pod refuses the new CPU limit"
kubectl create namespace podimm-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: podimm-lab

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: batch-runner
  namespace: podimm-lab
spec:
  containers:
  - name: runner
    image: nginx:1.25
    resources:
      limits:
        cpu: 100m

KUBEDRILL_EOF

cat > '/root/runner/pod.yaml' <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: batch-runner
  namespace: podimm-lab
spec:
  containers:
  - name: runner
    image: nginx:1.25
    resources:
      limits:
        cpu: 200m

KUBEDRILL_EOF
kubectl config set-context --current --namespace=podimm-lab >/dev/null
echo "✔ Ready. Namespace: podimm-lab. Read README.md, fix the cluster, then run ./check.sh"
