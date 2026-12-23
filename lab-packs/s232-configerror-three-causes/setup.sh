#!/usr/bin/env bash
# KubeBreak lab pack: Symptom set: three CreateContainerConfigError pods, three different causes (s232-configerror-three-causes)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Symptom set: three CreateContainerConfigError pods, three different causes"
kubectl create namespace triage-k --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: triage-k

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: front
  namespace: triage-k
spec:
  replicas: 1
  selector:
    matchLabels:
      app: front
  template:
    metadata:
      labels:
        app: front
    spec:
      containers:
      - name: front
        image: nginx:1.25
        envFrom:
        - configMapRef:
            name: front-config

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Secret
metadata:
  name: jobs-secret
  namespace: triage-k
stringData:
  TOKEN: abc123

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: jobs
  namespace: triage-k
spec:
  replicas: 1
  selector:
    matchLabels:
      app: jobs
  template:
    metadata:
      labels:
        app: jobs
    spec:
      containers:
      - name: jobs
        image: nginx:1.25
        env:
        - name: API_KEY
          valueFrom:
            secretKeyRef:
              name: jobs-secret
              key: API_KEY

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: ConfigMap
metadata:
  name: mail-config
  namespace: triage-k
data:
  smtp_host: mail.internal

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: mail
  namespace: triage-k
spec:
  replicas: 1
  selector:
    matchLabels:
      app: mail
  template:
    metadata:
      labels:
        app: mail
    spec:
      containers:
      - name: mail
        image: nginx:1.25
        env:
        - name: SMTP_HOST
          valueFrom:
            configMapKeyRef:
              name: mail-config
              key: SMTP_HOST

KUBEBREAK_EOF


kubectl config set-context --current --namespace=triage-k >/dev/null
echo "✔ Ready. Namespace: triage-k. Read README.md, fix the cluster, then run ./check.sh"
