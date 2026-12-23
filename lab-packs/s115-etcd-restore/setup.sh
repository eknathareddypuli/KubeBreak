#!/usr/bin/env bash
# KubeBreak lab pack: Restore etcd from the right snapshot (s115-etcd-restore)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Restore etcd from the right snapshot"
kubectl create namespace ops --dry-run=client -o yaml | kubectl apply -f -


cat > '/backup/etcd-0900.db' <<'KUBEBREAK_EOF'
{"etcd":"snapshot","rev":4121,"taken":"09:00"}
KUBEBREAK_EOF
cat > '/backup/etcd-1100.db' <<'KUBEBREAK_EOF'
{"etcd":"snapshot","rev":5033,"taken":"11:00"}
KUBEBREAK_EOF
cat > '/etc/kubernetes/manifests/etcd.yaml' <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: etcd
  namespace: kube-system
spec:
  containers:
  - name: etcd
    image: registry.k8s.io/etcd:3.5.15-0
    command:
    - etcd
    - --data-dir=/var/lib/etcd
    - --listen-client-urls=https://127.0.0.1:2379
    volumeMounts:
    - mountPath: /var/lib/etcd
      name: etcd-data
  volumes:
  - hostPath:
      path: /var/lib/etcd
      type: DirectoryOrCreate
    name: etcd-data

KUBEBREAK_EOF
kubectl config set-context --current --namespace=ops >/dev/null
echo "✔ Ready. Namespace: ops. Read README.md, fix the cluster, then run ./check.sh"
