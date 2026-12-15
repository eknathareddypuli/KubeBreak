#!/usr/bin/env bash
# KubeDrill lab pack: AppArmor profile named in the pod but not loaded on the node (s194-apparmor-load)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: AppArmor profile named in the pod but not loaded on the node"
kubectl create namespace aa-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: aa-lab

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: writer
  namespace: aa-lab
  labels:
    app: writer
spec:
  containers:
  - name: c
    image: nginx:1.25
    securityContext:
      appArmorProfile:
        type: Localhost
        localhostProfile: k8s-deny-write

KUBEDRILL_EOF

cat > '/etc/apparmor.d/k8s-deny-write' <<'KUBEDRILL_EOF'
#include <tunables/global>
profile k8s-deny-write flags=(attach_disconnected) {
  #include <abstractions/base>
  file,
  deny /** w,
}

KUBEDRILL_EOF
kubectl config set-context --current --namespace=aa-lab >/dev/null
echo "✔ Ready. Namespace: aa-lab. Read README.md, fix the cluster, then run ./check.sh"
