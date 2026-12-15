#!/usr/bin/env bash
# KubeDrill lab pack: Kubelet config: anonymous access, AlwaysAllow and the read-only port (s223-kubelet-hardening)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s223-kubelet-hardening. Try the lab first.
cat $HOME/kubelet-config.yaml
cat > $HOME/kubelet-config.yaml <<EOF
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
cgroupDriver: systemd
clusterDomain: cluster.local
EOF
cat $HOME/kubelet-config.yaml
