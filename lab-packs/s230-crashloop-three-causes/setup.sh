#!/usr/bin/env bash
# KubeDrill lab pack: Symptom set: three CrashLoopBackOff pods, three different causes (s230-crashloop-three-causes)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Symptom set: three CrashLoopBackOff pods, three different causes"
kubectl create namespace triage-c --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: triage-c

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: site
  namespace: triage-c
spec:
  replicas: 1
  selector:
    matchLabels:
      app: site
  template:
    metadata:
      labels:
        app: site
    spec:
      containers:
      - name: site
        image: nginx:1.25
        livenessProbe:
          httpGet:
            path: /healthz
            port: 80
          initialDelaySeconds: 1

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: crunch
  namespace: triage-c
spec:
  replicas: 1
  selector:
    matchLabels:
      app: crunch
  template:
    metadata:
      labels:
        app: crunch
    spec:
      containers:
      - name: crunch
        image: polinux/stress
        command: ["stress"]
        args: ["--vm", "1", "--vm-bytes", "150M", "--vm-hang", "1"]
        resources:
          limits:
            memory: 100Mi

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: batcher
  namespace: triage-c
spec:
  replicas: 1
  selector:
    matchLabels:
      app: batcher
  template:
    metadata:
      labels:
        app: batcher
    spec:
      containers:
      - name: batcher
        image: busybox:1.36
        command: ["sh", "-c", "echo starting; exit 3"]

KUBEDRILL_EOF


kubectl config set-context --current --namespace=triage-c >/dev/null
echo "✔ Ready. Namespace: triage-c. Read README.md, fix the cluster, then run ./check.sh"
