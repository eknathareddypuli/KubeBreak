#!/usr/bin/env bash
# KubeDrill lab pack: StatefulSet: one broken pod blocks the other two (s208-sts-parallel)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: StatefulSet: one broken pod blocks the other two"
kubectl create namespace sts-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: sts-lab

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: v1
kind: Service
metadata:
  name: cache
  namespace: sts-lab
spec:
  clusterIP: None
  selector:
    app: cache
  ports:
  - port: 6379

KUBEDRILL_EOF
kubectl apply -f - <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: cache
  namespace: sts-lab
spec:
  serviceName: cache
  replicas: 3
  selector:
    matchLabels:
      app: cache
  template:
    metadata:
      labels:
        app: cache
    spec:
      containers:
      - name: cache
        image: redis:badtag
        volumeMounts:
        - {name: data, mountPath: /data}
  volumeClaimTemplates:
  - metadata:
      name: data
    spec:
      accessModes: [ReadWriteOnce]
      resources:
        requests:
          storage: 1Gi

KUBEDRILL_EOF

cat > '/root/cache/sts.yaml' <<'KUBEDRILL_EOF'
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: cache
  namespace: sts-lab
spec:
  serviceName: cache
  replicas: 3
  podManagementPolicy: Parallel
  selector:
    matchLabels:
      app: cache
  template:
    metadata:
      labels:
        app: cache
    spec:
      containers:
      - name: cache
        image: redis:badtag
        volumeMounts:
        - {name: data, mountPath: /data}
  volumeClaimTemplates:
  - metadata:
      name: data
    spec:
      accessModes: [ReadWriteOnce]
      resources:
        requests:
          storage: 1Gi

KUBEDRILL_EOF
kubectl config set-context --current --namespace=sts-lab >/dev/null
echo "✔ Ready. Namespace: sts-lab. Read README.md, fix the cluster, then run ./check.sh"
