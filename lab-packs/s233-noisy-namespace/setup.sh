#!/usr/bin/env bash
# KubeDrill lab pack: A noisy namespace: fix the one real fault, leave the rest alone (s233-noisy-namespace)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: A noisy namespace: fix the one real fault, leave the rest alone"
kubectl create namespace depot --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: depot

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: tester
  namespace: depot
  labels:
    run: tester
spec:
  containers:
  - name: tester
    image: busybox:1.36
    command: ["sleep", "3600"]

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout
  namespace: depot
spec:
  replicas: 2
  selector:
    matchLabels:
      app: checkout
  template:
    metadata:
      labels:
        app: checkout
    spec:
      containers:
      - name: checkout
        image: nginx:1.25

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Service
metadata:
  name: checkout
  namespace: depot
spec:
  selector:
    app: checkout
  ports:
  - port: 80
    targetPort: 8081

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: gpu-batch
  namespace: depot
spec:
  replicas: 1
  selector:
    matchLabels:
      app: gpu-batch
  template:
    metadata:
      labels:
        app: gpu-batch
    spec:
      nodeSelector:
        accelerator: gpu
      containers:
      - name: gpu-batch
        image: nginx:1.25

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: batch/v1
kind: CronJob
metadata:
  name: audit-export
  namespace: depot
spec:
  schedule: "0 2 * * *"
  suspend: true
  jobTemplate:
    spec:
      template:
        spec:
          restartPolicy: Never
          containers:
          - name: export
            image: busybox:1.36
            command: ["sh", "-c", "echo export"]

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: batch/v1
kind: Job
metadata:
  name: migrate-v2
  namespace: depot
spec:
  template:
    spec:
      restartPolicy: Never
      containers:
      - name: migrate
        image: busybox:1.36
        command: ["sh", "-c", "echo migrated"]

KUBEDRILL_EOF


kubectl config set-context --current --namespace=depot >/dev/null
echo "✔ Ready. Namespace: depot. Read README.md, fix the cluster, then run ./check.sh"
