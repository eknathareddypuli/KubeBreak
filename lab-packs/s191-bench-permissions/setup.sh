#!/usr/bin/env bash
# KubeBreak lab pack: kube-bench FAILs: fix file permissions and ownership (s191-bench-permissions)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: kube-bench FAILs: fix file permissions and ownership"
kubectl create namespace default --dry-run=client -o yaml | kubectl apply -f -


cat > '/root/kube-bench.txt' <<'KUBEBREAK_EOF'
[FAIL] 1.1.2 Ensure that the API server pod specification file permissions are set to 600 or more restrictive
[FAIL] 1.1.12 Ensure that the etcd data directory ownership is set to etcd:etcd
[FAIL] 4.1.1 Ensure that the kubelet service file permissions are set to 600 or more restrictive
[FAIL] 4.1.5 Ensure that the --kubeconfig kubelet.conf file permissions are set to 600 or more restrictive
[PASS] 1.1.1 Ensure that the API server pod specification file ownership is set to root:root
== Summary master == 4 checks FAIL, 1 checks PASS

KUBEBREAK_EOF
cat > '/etc/kubernetes/manifests/kube-apiserver.yaml' <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Pod
metadata:
  name: kube-apiserver

KUBEBREAK_EOF
cat > '/etc/kubernetes/kubelet.conf' <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Config

KUBEBREAK_EOF
cat > '/etc/systemd/system/kubelet.service.d/10-kubeadm.conf' <<'KUBEBREAK_EOF'
[Service]
ExecStart=/usr/bin/kubelet

KUBEBREAK_EOF
cat > '/var/lib/etcd/member/snap/db' <<'KUBEBREAK_EOF'
x
KUBEBREAK_EOF
kubectl config set-context --current --namespace=default >/dev/null
echo "✔ Ready. Namespace: default. Read README.md, fix the cluster, then run ./check.sh"
