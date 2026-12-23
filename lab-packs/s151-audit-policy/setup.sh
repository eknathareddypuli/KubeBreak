#!/usr/bin/env bash
# KubeBreak lab pack: Write the audit policy: log secret access, but never its content (s151-audit-policy)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Write the audit policy: log secret access, but never its content"
kubectl create namespace kube-system --dry-run=client -o yaml | kubectl apply -f -


cat > '/etc/kubernetes/audit-policy.yaml' <<'KUBEBREAK_EOF'
apiVersion: audit.k8s.io/v1
kind: Policy
rules:
- level: RequestResponse

KUBEBREAK_EOF
cat > '/etc/kubernetes/manifests/kube-apiserver.yaml' <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: kube-apiserver-cp1
  namespace: kube-system
spec:
  containers:
  - name: kube-apiserver
    image: registry.k8s.io/kube-apiserver:v1.30.2
    command:
    - kube-apiserver
    - --advertise-address=10.0.0.10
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
kubectl config set-context --current --namespace=kube-system >/dev/null
echo "✔ Ready. Namespace: kube-system. Read README.md, fix the cluster, then run ./check.sh"
