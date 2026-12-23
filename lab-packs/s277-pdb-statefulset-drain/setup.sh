#!/usr/bin/env bash
# KubeBreak lab pack: Drain hangs on a StatefulSet: the budget allows zero disruptions (s277-pdb-statefulset-drain)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Drain hangs on a StatefulSet: the budget allows zero disruptions"
kubectl create namespace data --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: data


KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: store
  namespace: data
spec:
  serviceName: store
  replicas: 3
  selector:
    matchLabels: {app: store}
  template:
    metadata:
      labels: {app: store}
    spec:
      containers:
      - name: store
        image: nginx:1.25

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: store-pdb
  namespace: data
spec:
  minAvailable: 3
  selector:
    matchLabels: {app: store}

KUBEBREAK_EOF


kubectl config set-context --current --namespace=data >/dev/null
echo "✔ Ready. Namespace: data. Read README.md, fix the cluster, then run ./check.sh"
