#!/usr/bin/env bash
# KubeDrill lab pack: Incident: the Pi-Day replay (s95-pi-day-replay)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Incident: the Pi-Day replay"
kubectl create namespace shop --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: policy

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: shop

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: legacy

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: ConfigMap
metadata:
  name: stuck
  namespace: legacy
  finalizers:
  - example.com/cleanup
data:
  a: "1"

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: policy-hook
  namespace: policy
spec:
  replicas: 1
  selector:
    matchLabels:
      app: policy-hook
  template:
    metadata:
      labels:
        app: policy-hook
    spec:
      containers:
      - name: app
        image: nginx:1.25


KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Service
metadata:
  name: policy-hook
  namespace: policy
spec:
  selector:
    app: policy-hook
  ports:
  - port: 443
    targetPort: 80

KUBEDRILL_EOF
kubectl label ns policy policy-hook=skip
kubectl scale deploy policy-hook -n policy --replicas=0
kubectl apply -f - <<EOF
apiVersion: admissionregistration.k8s.io/v1
kind: ValidatingWebhookConfiguration
metadata:
  name: policy-guard
webhooks:
- name: pods.policy.example.com
  failurePolicy: Fail
  sideEffects: None
  admissionReviewVersions: ["v1"]
  namespaceSelector:
    matchExpressions:
    - key: policy-hook
      operator: NotIn
      values: ["skip"]
  rules:
  - apiGroups: [""]
    apiVersions: ["v1"]
    operations: ["CREATE"]
    resources: ["pods"]
  clientConfig:
    service:
      name: policy-hook
      namespace: policy
      path: /validate
      port: 443
EOF
kubectl create deployment web --image=nginx:1.25 --replicas=2 -n shop
kubectl delete ns legacy

kubectl config set-context --current --namespace=shop >/dev/null
echo "✔ Ready. Namespace: shop. Read README.md, fix the cluster, then run ./check.sh"
