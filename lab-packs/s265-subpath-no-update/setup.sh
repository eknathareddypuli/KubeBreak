#!/usr/bin/env bash
# KubeBreak lab pack: The ConfigMap changed but the app still sees the old file (s265-subpath-no-update)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: The ConfigMap changed but the app still sees the old file"
kubectl create namespace conf --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: conf


KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: ConfigMap
metadata:
  name: site
  namespace: conf
data:
  app.conf: "mode=prod"

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
  namespace: conf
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
      volumes:
      - name: cfg
        configMap: {name: site}
      containers:
      - name: nginx
        image: nginx:1.25
        volumeMounts:
        - {name: cfg, mountPath: /etc/app.conf, subPath: app.conf}

KUBEBREAK_EOF


kubectl config set-context --current --namespace=conf >/dev/null
echo "✔ Ready. Namespace: conf. Read README.md, fix the cluster, then run ./check.sh"
