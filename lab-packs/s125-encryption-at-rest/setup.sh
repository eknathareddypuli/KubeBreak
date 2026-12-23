#!/usr/bin/env bash
# KubeBreak lab pack: Encrypt Secrets at rest in etcd (s125-encryption-at-rest)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Encrypt Secrets at rest in etcd"
kubectl create namespace secops --dry-run=client -o yaml | kubectl apply -f -


cat > '/etc/kubernetes/manifests/kube-apiserver.yaml' <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: kube-apiserver
  namespace: kube-system
spec:
  containers:
  - name: kube-apiserver
    image: registry.k8s.io/kube-apiserver:v1.34.0
    command:
    - kube-apiserver
    - --advertise-address=192.168.49.2
    - --authorization-mode=Node,RBAC
    - --etcd-servers=https://127.0.0.1:2379
    volumeMounts:
    - mountPath: /etc/kubernetes/pki
      name: k8s-certs
      readOnly: true
  volumes:
  - hostPath:
      path: /etc/kubernetes/pki
      type: DirectoryOrCreate
    name: k8s-certs

KUBEBREAK_EOF
kubectl config set-context --current --namespace=secops >/dev/null
echo "✔ Ready. Namespace: secops. Read README.md, fix the cluster, then run ./check.sh"
