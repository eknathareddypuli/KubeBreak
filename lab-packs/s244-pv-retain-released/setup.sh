#!/usr/bin/env bash
# KubeDrill lab pack: Keep the data: Retain, Released and re-bind a PV (s244-pv-retain-released)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Keep the data: Retain, Released and re-bind a PV"
kubectl create namespace ledger --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: ledger

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: PersistentVolume
metadata:
  name: ledger-pv
spec:
  capacity:
    storage: 1Gi
  accessModes: ["ReadWriteOnce"]
  persistentVolumeReclaimPolicy: Delete
  storageClassName: manual
  hostPath:
    path: /data/ledger

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: pgdata
  namespace: ledger
spec:
  storageClassName: manual
  accessModes: ["ReadWriteOnce"]
  resources:
    requests:
      storage: 1Gi

KUBEDRILL_EOF


kubectl config set-context --current --namespace=ledger >/dev/null
echo "✔ Ready. Namespace: ledger. Read README.md, fix the cluster, then run ./check.sh"
