#!/usr/bin/env bash
# KubeBreak lab pack: Four workers, one is flooding its log: find it and quiet it (s256-logs-find-noisy)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Four workers, one is flooding its log: find it and quiet it"
kubectl create namespace fleet --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: fleet


KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: w1
  namespace: fleet
spec:
  replicas: 1
  selector:
    matchLabels:
      app: w1
  template:
    metadata:
      labels:
        app: w1
    spec:
      containers:
      - name: w
        image: busybox:1.36
        command: ["sh", "-c", "echo 'info: started'; sleep 3600"]

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: w2
  namespace: fleet
spec:
  replicas: 1
  selector:
    matchLabels:
      app: w2
  template:
    metadata:
      labels:
        app: w2
    spec:
      containers:
      - name: w
        image: busybox:1.36
        command: ["sh", "-c", "echo 'info: started'; sleep 3600"]

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: w3
  namespace: fleet
spec:
  replicas: 1
  selector:
    matchLabels:
      app: w3
  template:
    metadata:
      labels:
        app: w3
    spec:
      containers:
      - name: w
        image: busybox:1.36
        command: ["sh", "-c", "while true; do echo 'ERROR queue full, retrying'; sleep 1; done"]

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: w4
  namespace: fleet
spec:
  replicas: 1
  selector:
    matchLabels:
      app: w4
  template:
    metadata:
      labels:
        app: w4
    spec:
      containers:
      - name: w
        image: busybox:1.36
        command: ["sh", "-c", "echo 'info: started'; sleep 3600"]

KUBEBREAK_EOF


kubectl config set-context --current --namespace=fleet >/dev/null
echo "✔ Ready. Namespace: fleet. Read README.md, fix the cluster, then run ./check.sh"
