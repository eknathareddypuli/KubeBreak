#!/usr/bin/env bash
# KubeBreak lab pack: Ingress that never serves: class, TLS Secret, backend port (s247-ingress-three-faults)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Ingress that never serves: class, TLS Secret, backend port"
kubectl create namespace edge --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: edge

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: networking.k8s.io/v1
kind: IngressClass
metadata:
  name: nginx
spec:
  controller: k8s.io/ingress-nginx

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: site
  namespace: edge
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
        ports:
        - containerPort: 80

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Service
metadata:
  name: site
  namespace: edge
spec:
  selector:
    app: site
  ports:
  - port: 80
    targetPort: 80

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Secret
metadata:
  name: site-tls
  namespace: default
type: kubernetes.io/tls
stringData:
  tls.crt: LS0tZmFrZQ==
  tls.key: LS0tZmFrZQ==

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: site
  namespace: edge
spec:
  tls:
  - hosts: ["site.example.test"]
    secretName: site-tls
  rules:
  - host: site.example.test
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: site
            port:
              number: 8080

KUBEBREAK_EOF


kubectl config set-context --current --namespace=edge >/dev/null
echo "✔ Ready. Namespace: edge. Read README.md, fix the cluster, then run ./check.sh"
