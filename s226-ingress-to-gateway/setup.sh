#!/usr/bin/env bash
# KubeBreak lab pack: Migrate an Ingress to the Gateway API (s226-ingress-to-gateway)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Migrate an Ingress to the Gateway API"
kubectl create namespace mig --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: mig

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Service
metadata:
  name: shop
  namespace: mig
spec:
  selector:
    app: shop
  ports:
  - port: 80
    targetPort: 80

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Service
metadata:
  name: landing
  namespace: mig
spec:
  selector:
    app: landing
  ports:
  - port: 80
    targetPort: 80

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: site
  namespace: mig
spec:
  ingressClassName: nginx
  rules:
  - host: site.example.com
    http:
      paths:
      - path: /shop
        pathType: Prefix
        backend:
          service:
            name: shop
            port:
              number: 80
      - path: /
        pathType: Prefix
        backend:
          service:
            name: landing
            port:
              number: 80

KUBEBREAK_EOF


kubectl config set-context --current --namespace=mig >/dev/null
echo "✔ Ready. Namespace: mig. Read README.md, fix the cluster, then run ./check.sh"
