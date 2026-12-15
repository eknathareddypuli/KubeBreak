#!/usr/bin/env bash
# KubeDrill lab pack: Kubelet config: anonymous access, AlwaysAllow and the read-only port (s223-kubelet-hardening)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Kubelet config: anonymous access, AlwaysAllow and the read-only port"
kubectl create namespace default --dry-run=client -o yaml | kubectl apply -f -


cat > "$HOME/kubelet-config.yaml" <<'KUBEDRILL_EOF'
apiVersion: kubelet.config.k8s.io/v1beta1
kind: KubeletConfiguration
authentication:
  anonymous:
    enabled: true
  webhook:
    enabled: true
  x509:
    clientCAFile: /etc/kubernetes/pki/ca.crt
authorization:
  mode: AlwaysAllow
readOnlyPort: 10255
cgroupDriver: systemd
clusterDomain: cluster.local

KUBEDRILL_EOF
kubectl config set-context --current --namespace=default >/dev/null
echo "✔ Ready. Namespace: default. Read README.md, fix the cluster, then run ./check.sh"
