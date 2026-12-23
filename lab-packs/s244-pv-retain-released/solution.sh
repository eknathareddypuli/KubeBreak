#!/usr/bin/env bash
# KubeBreak lab pack: Keep the data: Retain, Released and re-bind a PV (s244-pv-retain-released)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s244-pv-retain-released. Try the lab first.
kubectl patch pv ledger-pv -p '{"spec":{"persistentVolumeReclaimPolicy":"Retain"}}'
kubectl delete pvc pgdata -n ledger
kubectl patch pv ledger-pv -p '{"spec":{"claimRef":null}}'
kubectl apply -f - <<EOF
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: pgdata-restored
  namespace: ledger
spec:
  storageClassName: manual
  volumeName: ledger-pv
  accessModes: ["ReadWriteOnce"]
  resources:
    requests:
      storage: 1Gi
EOF
