#!/usr/bin/env bash
# KubeBreak lab pack: Service unreachable: climb the ladder (s84-service-ladder)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Service unreachable: climb the ladder"
kubectl create namespace store --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: store

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
  namespace: store
spec:
  replicas: 2
  selector:
    matchLabels:
      app: web
  template:
    metadata:
      labels:
        app: web
    spec:
      containers:
      - name: app
        image: nginx:1.25
        ports:
        - containerPort: 80


KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Service
metadata:
  name: web
  namespace: store
spec:
  selector:
    app: webapp
  ports:
  - port: 80
    targetPort: 8080

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny
  namespace: store
spec:
  podSelector: {}
  policyTypes: ["Ingress"]

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: tester
  namespace: store
  labels:
    run: tester
spec:
  containers:
  - name: tester
    image: busybox:1.36
    command: ["sleep", "3600"]

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: kd-noise

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Service
metadata:
  name: reports-svc
  namespace: kd-noise
  labels:
    kubebreak/noise: "true"
spec:
  selector:
    app: reports-retired
  ports:
  - port: 80

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: metrics-agent-old
  namespace: kd-noise
  labels:
    kubebreak/noise: "true"
spec:
  replicas: 1
  selector:
    matchLabels:
      app: metrics-agent-old
  template:
    metadata:
      labels:
        app: metrics-agent-old
    spec:
      containers:
      - name: agent
        image: nginx:1.25
        command: ["sh", "-c", "echo agent v1 is retired; exit 1"]

KUBEBREAK_EOF


kubectl config set-context --current --namespace=store >/dev/null
echo "✔ Ready. Namespace: store. Read README.md, fix the cluster, then run ./check.sh"
