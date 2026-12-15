#!/usr/bin/env bash
# KubeDrill lab pack: Volume node affinity conflict: the disk is on a different node (s199-pv-node-affinity)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Volume node affinity conflict: the disk is on a different node"
kubectl create namespace pvaff-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: pvaff-lab

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: PersistentVolume
metadata:
  name: db-pv
spec:
  capacity:
    storage: 1Gi
  accessModes: [ReadWriteOnce]
  persistentVolumeReclaimPolicy: Retain
  storageClassName: local-disks
  local:
    path: /mnt/disks/db
  nodeAffinity:
    required:
      nodeSelectorTerms:
      - matchExpressions:
        - key: kubernetes.io/hostname
          operator: In
          values: [worker9]

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: db-data
  namespace: pvaff-lab
spec:
  storageClassName: local-disks
  accessModes: [ReadWriteOnce]
  resources:
    requests:
      storage: 1Gi

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: db
  namespace: pvaff-lab
spec:
  containers:
  - name: db
    image: nginx:1.25
    volumeMounts:
    - name: data
      mountPath: /data
  volumes:
  - name: data
    persistentVolumeClaim:
      claimName: db-data

KUBEDRILL_EOF

cat > '/root/db/pv.yaml' <<'KUBEDRILL_EOF'
apiVersion: v1
kind: PersistentVolume
metadata:
  name: db-pv
spec:
  capacity:
    storage: 1Gi
  accessModes: [ReadWriteOnce]
  persistentVolumeReclaimPolicy: Retain
  storageClassName: local-disks
  local:
    path: /mnt/disks/db
  nodeAffinity:
    required:
      nodeSelectorTerms:
      - matchExpressions:
        - key: kubernetes.io/hostname
          operator: In
          values: [worker9]

KUBEDRILL_EOF
cat > '/root/db/pvc.yaml' <<'KUBEDRILL_EOF'
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: db-data
  namespace: pvaff-lab
spec:
  storageClassName: local-disks
  accessModes: [ReadWriteOnce]
  resources:
    requests:
      storage: 1Gi

KUBEDRILL_EOF
cat > '/root/db/pod.yaml' <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: db
  namespace: pvaff-lab
spec:
  containers:
  - name: db
    image: nginx:1.25
    volumeMounts:
    - name: data
      mountPath: /data
  volumes:
  - name: data
    persistentVolumeClaim:
      claimName: db-data

KUBEDRILL_EOF
kubectl config set-context --current --namespace=pvaff-lab >/dev/null
echo "✔ Ready. Namespace: pvaff-lab. Read README.md, fix the cluster, then run ./check.sh"
