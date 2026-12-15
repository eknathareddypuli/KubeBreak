#!/usr/bin/env bash
# KubeDrill lab pack: Manifests from the old cluster: removed API versions (s184-removed-apis)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Manifests from the old cluster: removed API versions"
kubectl create namespace api-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: api-lab

KUBEDRILL_EOF

cat > '/root/old/deploy.yaml' <<'KUBEDRILL_EOF'
apiVersion: extensions/v1beta1
kind: Deployment
metadata:
  name: shop
  namespace: api-lab
spec:
  replicas: 2
  template:
    metadata:
      labels:
        app: shop
    spec:
      containers:
      - name: web
        image: nginx:1.25

KUBEDRILL_EOF
cat > '/root/old/ingress.yaml' <<'KUBEDRILL_EOF'
apiVersion: networking.k8s.io/v1beta1
kind: Ingress
metadata:
  name: shop
  namespace: api-lab
spec:
  rules:
  - host: shop.example.com
    http:
      paths:
      - path: /
        backend:
          serviceName: shop
          servicePort: 80

KUBEDRILL_EOF
cat > '/root/old/cronjob.yaml' <<'KUBEDRILL_EOF'
apiVersion: batch/v1beta1
kind: CronJob
metadata:
  name: cleanup
  namespace: api-lab
spec:
  schedule: "*/10 * * * *"
  jobTemplate:
    spec:
      template:
        spec:
          restartPolicy: Never
          containers:
          - name: c
            image: busybox:1.36
            command: ["sh", "-c", "echo cleaning"]

KUBEDRILL_EOF
kubectl config set-context --current --namespace=api-lab >/dev/null
echo "✔ Ready. Namespace: api-lab. Read README.md, fix the cluster, then run ./check.sh"
