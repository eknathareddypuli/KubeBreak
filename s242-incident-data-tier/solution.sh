#!/usr/bin/env bash
# KubeDrill lab pack: Incident: the reporting tier will not start (s242-incident-data-tier)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s242-incident-data-tier. Try the lab first.
kubectl get storageclass
kubectl delete pvc report-data -n reports --wait=false
kubectl apply -f - <<EOF
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: report-data
  namespace: reports
spec:
  storageClassName: standard
  accessModes: [ReadWriteOnce]
  resources:
    requests:
      storage: 1Gi
EOF
kubectl patch secret report-db -n reports -p '{"data":{"password":"czNjcjN0LXZhbHVl"}}'
kubectl rollout restart deploy/report -n reports
kubectl get pods -n reports
