#!/usr/bin/env bash
# KubeDrill lab pack: Symptom set: three pods Pending, three different causes (s229-pending-three-causes)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Symptom set: three pods Pending, three different causes"
kubectl create namespace triage-p --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: triage-p

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: ledger
  namespace: triage-p
spec:
  replicas: 1
  selector:
    matchLabels:
      app: ledger
  template:
    metadata:
      labels:
        app: ledger
    spec:
      nodeSelector:
        disktype: ssd
      containers:
      - name: ledger
        image: nginx:1.25

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: mailer
  namespace: triage-p
spec:
  replicas: 1
  selector:
    matchLabels:
      app: mailer
  template:
    metadata:
      labels:
        app: mailer
    spec:
      containers:
      - name: mailer
        image: nginx:1.25
        resources:
          requests:
            memory: 64Gi

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: render-data
  namespace: triage-p
spec:
  storageClassName: fast-ssd
  accessModes: [ReadWriteOnce]
  resources:
    requests:
      storage: 1Gi

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: render
  namespace: triage-p
spec:
  replicas: 1
  selector:
    matchLabels:
      app: render
  template:
    metadata:
      labels:
        app: render
    spec:
      volumes:
      - name: data
        persistentVolumeClaim:
          claimName: render-data
      containers:
      - name: render
        image: nginx:1.25
        volumeMounts:
        - name: data
          mountPath: /data

KUBEDRILL_EOF


kubectl config set-context --current --namespace=triage-p >/dev/null
echo "✔ Ready. Namespace: triage-p. Read README.md, fix the cluster, then run ./check.sh"
