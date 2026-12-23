#!/usr/bin/env bash
# KubeBreak lab pack: Pods will not create: dead admission webhook (s72-dead-webhook)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Pods will not create: dead admission webhook"
kubectl create namespace shop --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: policy
  labels:
    policy-hook: skip

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: shop

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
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
      - name: policy-hook
        image: nginx:1.25

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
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

KUBEBREAK_EOF
kubectl scale deploy policy-hook -n policy --replicas=0
kubectl apply -f - <<EOF
apiVersion: admissionregistration.k8s.io/v1
kind: ValidatingWebhookConfiguration
metadata:
  name: policy-guard
webhooks:
- name: pods.policy.example.com
  failurePolicy: Fail
  timeoutSeconds: 10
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

kubectl config set-context --current --namespace=shop >/dev/null
echo "✔ Ready. Namespace: shop. Read README.md, fix the cluster, then run ./check.sh"
