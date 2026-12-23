#!/usr/bin/env bash
# KubeBreak lab pack: A pod with a Localhost seccomp profile will not start (s193-seccomp-localhost)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: A pod with a Localhost seccomp profile will not start"
kubectl create namespace sec-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: sec-lab

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: locked
  namespace: sec-lab
  labels:
    app: locked
spec:
  securityContext:
    seccompProfile:
      type: Localhost
      localhostProfile: profiles/block-chmod.json
  containers:
  - name: c
    image: nginx:1.25

KUBEBREAK_EOF

cat > '/root/profiles/block-chmod.json' <<'KUBEBREAK_EOF'
{"defaultAction":"SCMP_ACT_ALLOW","syscalls":[{"names":["chmod","fchmod","fchmodat"],"action":"SCMP_ACT_ERRNO"}]}
KUBEBREAK_EOF
kubectl config set-context --current --namespace=sec-lab >/dev/null
echo "✔ Ready. Namespace: sec-lab. Read README.md, fix the cluster, then run ./check.sh"
