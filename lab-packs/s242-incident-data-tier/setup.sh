#!/usr/bin/env bash
# KubeBreak lab pack: Incident: the reporting tier will not start (s242-incident-data-tier)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Incident: the reporting tier will not start"
kubectl create namespace reports --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: reports

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: report-data
  namespace: reports
spec:
  storageClassName: fast
  accessModes: [ReadWriteOnce]
  resources:
    requests:
      storage: 1Gi

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Secret
metadata:
  name: report-db
  namespace: reports
stringData:
  pass: s3cr3t-value

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: report
  namespace: reports
spec:
  replicas: 1
  selector:
    matchLabels:
      app: report
  template:
    metadata:
      labels:
        app: report
    spec:
      volumes:
      - name: d
        persistentVolumeClaim:
          claimName: report-data
      containers:
      - name: report
        image: nginx:1.25
        env:
        - name: DB_PASSWORD
          valueFrom:
            secretKeyRef:
              name: report-db
              key: password
        volumeMounts:
        - {name: d, mountPath: /data}

KUBEBREAK_EOF


kubectl config set-context --current --namespace=reports >/dev/null
echo "✔ Ready. Namespace: reports. Read README.md, fix the cluster, then run ./check.sh"
