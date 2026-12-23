#!/usr/bin/env bash
# KubeBreak lab pack: Two init containers in the wrong order (s261-init-order)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Two init containers in the wrong order"
kubectl create namespace boot --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: boot


KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: app
  namespace: boot
spec:
  replicas: 1
  selector:
    matchLabels:
      app: app
  template:
    metadata:
      labels:
        app: app
    spec:
      volumes:
      - {name: work, emptyDir: {}}
      initContainers:
      - name: wait-config
        image: busybox:1.36
        command: ["sh","-c","cat /work/config.json"]
        volumeMounts:
        - {name: work, mountPath: /work}
      - name: make-config
        image: busybox:1.36
        command: ["sh","-c","echo {} > /work/config.json"]
        volumeMounts:
        - {name: work, mountPath: /work}
      containers:
      - name: app
        image: nginx:1.25
        volumeMounts:
        - {name: work, mountPath: /work}

KUBEBREAK_EOF


kubectl config set-context --current --namespace=boot >/dev/null
echo "✔ Ready. Namespace: boot. Read README.md, fix the cluster, then run ./check.sh"
