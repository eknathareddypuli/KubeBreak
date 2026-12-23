#!/usr/bin/env bash
# KubeBreak lab pack: Symptom set: three Services answer nothing, three different causes (s231-noendpoints-three-causes)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Symptom set: three Services answer nothing, three different causes"
kubectl create namespace triage-s --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: triage-s

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: tester
  namespace: triage-s
  labels:
    run: tester
spec:
  containers:
  - name: tester
    image: busybox:1.36
    command: ["sleep", "3600"]

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: shop
  namespace: triage-s
spec:
  replicas: 1
  selector:
    matchLabels:
      app: shop
  template:
    metadata:
      labels:
        app: shop
    spec:
      containers:
      - name: shop
        image: nginx:1.25

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Service
metadata:
  name: shop
  namespace: triage-s
spec:
  selector:
    app: shopp
  ports:
  - port: 80
    targetPort: 80

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: blog
  namespace: triage-s
spec:
  replicas: 1
  selector:
    matchLabels:
      app: blog
  template:
    metadata:
      labels:
        app: blog
    spec:
      containers:
      - name: blog
        image: nginx:1.25

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Service
metadata:
  name: blog
  namespace: triage-s
spec:
  selector:
    app: blog
  ports:
  - port: 80
    targetPort: 8080

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: docs
  namespace: triage-s
spec:
  replicas: 1
  selector:
    matchLabels:
      app: docs
  template:
    metadata:
      labels:
        app: docs
    spec:
      containers:
      - name: docs
        image: nginx:1.25
        readinessProbe:
          httpGet:
            path: /ready
            port: 80

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Service
metadata:
  name: docs
  namespace: triage-s
spec:
  selector:
    app: docs
  ports:
  - port: 80
    targetPort: 80

KUBEBREAK_EOF


kubectl config set-context --current --namespace=triage-s >/dev/null
echo "✔ Ready. Namespace: triage-s. Read README.md, fix the cluster, then run ./check.sh"
