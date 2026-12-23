#!/usr/bin/env bash
# KubeBreak lab pack: Two workers, one taint, one rule too strict: get everything running (s238-two-workers-four-rules)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Two workers, one taint, one rule too strict: get everything running"
kubectl create namespace fleet --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: fleet

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: DaemonSet
metadata:
  name: agent
  namespace: fleet
spec:
  selector:
    matchLabels:
      app: agent
  template:
    metadata:
      labels:
        app: agent
    spec:
      containers:
      - name: agent
        image: busybox:1.36
        command: ["sleep", "3600"]

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
  namespace: fleet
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
      affinity:
        podAntiAffinity:
          requiredDuringSchedulingIgnoredDuringExecution:
          - labelSelector:
              matchLabels:
                app: web
            topologyKey: kubernetes.io/hostname
      tolerations:
      - key: team
        operator: Equal
        value: data
        effect: NoSchedule
      containers:
      - name: web
        image: nginx:1.25

KUBEBREAK_EOF
kubectl taint nodes worker2 team=data:NoSchedule

kubectl config set-context --current --namespace=fleet >/dev/null
echo "✔ Ready. Namespace: fleet. Read README.md, fix the cluster, then run ./check.sh"
