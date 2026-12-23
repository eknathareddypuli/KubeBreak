#!/usr/bin/env bash
# KubeBreak lab pack: Harden the kubelet: no anonymous access, no AlwaysAllow, no read-only port (s190-kubelet-hardening)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Harden the kubelet: no anonymous access, no AlwaysAllow, no read-only port"
kubectl create namespace default --dry-run=client -o yaml | kubectl apply -f -


cat > '/var/lib/kubelet/config.yaml' <<'KUBEBREAK_EOF'
apiVersion: kubelet.config.k8s.io/v1beta1
kind: KubeletConfiguration
authentication:
  anonymous:
    enabled: true
  webhook:
    enabled: false
  x509:
    clientCAFile: /etc/kubernetes/pki/ca.crt
authorization:
  mode: AlwaysAllow
readOnlyPort: 10255
clusterDNS:
- 10.96.0.10
clusterDomain: cluster.local
cgroupDriver: systemd

KUBEBREAK_EOF
kubectl config set-context --current --namespace=default >/dev/null
echo "✔ Ready. Namespace: default. Read README.md, fix the cluster, then run ./check.sh"
