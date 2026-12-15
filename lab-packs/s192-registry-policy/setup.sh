#!/usr/bin/env bash
# KubeDrill lab pack: Only images from the internal registry: a ValidatingAdmissionPolicy (s192-registry-policy)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Only images from the internal registry: a ValidatingAdmissionPolicy"
kubectl create namespace reg-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: reg-lab
  labels:
    registry-policy: enforced

KUBEDRILL_EOF


kubectl config set-context --current --namespace=reg-lab >/dev/null
echo "✔ Ready. Namespace: reg-lab. Read README.md, fix the cluster, then run ./check.sh"
