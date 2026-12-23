#!/usr/bin/env bash
# KubeBreak lab pack: Run untrusted code in a sandbox: RuntimeClass (s124-runtimeclass)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Run untrusted code in a sandbox: RuntimeClass"
kubectl create namespace untrusted --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: upload-scan
  namespace: untrusted
spec:
  replicas: 2
  selector:
    matchLabels:
      app: upload-scan
  template:
    metadata:
      labels:
        app: upload-scan
    spec:
      runtimeClassName: gvisor
      containers:
      - name: upload-scan
        image: nginx:1.25

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: thumbnailer
  namespace: untrusted
spec:
  replicas: 1
  selector:
    matchLabels:
      app: thumbnailer
  template:
    metadata:
      labels:
        app: thumbnailer
    spec:
      containers:
      - name: thumbnailer
        image: nginx:1.25

KUBEBREAK_EOF


kubectl config set-context --current --namespace=untrusted >/dev/null
echo "✔ Ready. Namespace: untrusted. Read README.md, fix the cluster, then run ./check.sh"
