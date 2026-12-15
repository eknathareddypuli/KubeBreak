#!/usr/bin/env bash
# KubeDrill lab pack: Topology spread: three pods stay Pending with free nodes (s198-topology-spread)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Topology spread: three pods stay Pending with free nodes"
kubectl create namespace spread-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: spread-lab

KUBEDRILL_EOF
kubectl label node worker1 topology.kubernetes.io/zone=a
kubectl label node worker2 topology.kubernetes.io/zone=b
kubectl apply -f - <<EOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: hog
  namespace: spread-lab
spec:
  replicas: 1
  selector:
    matchLabels:
      app: hog
  template:
    metadata:
      labels:
        app: hog
    spec:
      nodeSelector:
        topology.kubernetes.io/zone: b
      containers:
      - name: hog
        image: nginx:1.25
        resources:
          requests:
            cpu: 3500m
EOF
kubectl apply -f - <<EOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
  namespace: spread-lab
spec:
  replicas: 4
  selector:
    matchLabels:
      app: web
  template:
    metadata:
      labels:
        app: web
    spec:
      topologySpreadConstraints:
      - maxSkew: 1
        topologyKey: topology.kubernetes.io/zone
        whenUnsatisfiable: DoNotSchedule
        labelSelector:
          matchLabels:
            app: web
      containers:
      - name: web
        image: nginx:1.25
        resources:
          requests:
            cpu: 600m
EOF

kubectl config set-context --current --namespace=spread-lab >/dev/null
echo "✔ Ready. Namespace: spread-lab. Read README.md, fix the cluster, then run ./check.sh"
