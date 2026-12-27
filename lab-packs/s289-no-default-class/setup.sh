#!/usr/bin/env bash
# KubeBreak lab pack: Storage: a claim with no class and no default (s289-no-default-class)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Storage: a claim with no class and no default"
kubectl create namespace cache --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: cache

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: standard
  annotations:
    storageclass.kubernetes.io/is-default-class: "false"
provisioner: rancher.io/local-path
volumeBindingMode: Immediate
reclaimPolicy: Delete

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: cache-data
  namespace: cache
  annotations:
    kubebreak/original: "yes"
spec:
  accessModes: [ReadWriteOnce]
  resources:
    requests:
      storage: 1Gi

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: cache
  namespace: cache
  labels:
    app: cache
spec:
  containers:
  - name: cache
    image: nginx:1.25
    volumeMounts:
    - name: d
      mountPath: /cache
  volumes:
  - name: d
    persistentVolumeClaim:
      claimName: cache-data

KUBEBREAK_EOF


kubectl config set-context --current --namespace=cache >/dev/null
echo "✔ Ready. Namespace: cache. Read README.md, fix the cluster, then run ./check.sh"
