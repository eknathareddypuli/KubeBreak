#!/usr/bin/env bash
# KubeDrill lab pack: Harden the kubelet: no anonymous access, no AlwaysAllow, no read-only port (s190-kubelet-hardening)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s190-kubelet-hardening. Try the lab first.
cat > /var/lib/kubelet/config.yaml <<'EOF'
apiVersion: kubelet.config.k8s.io/v1beta1
kind: KubeletConfiguration
authentication:
  anonymous:
    enabled: false
  webhook:
    enabled: true
  x509:
    clientCAFile: /etc/kubernetes/pki/ca.crt
authorization:
  mode: Webhook
readOnlyPort: 0
clusterDNS:
- 10.96.0.10
clusterDomain: cluster.local
cgroupDriver: systemd
EOF
