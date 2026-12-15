#!/usr/bin/env bash
# KubeDrill lab pack: Encrypt Secrets at rest in etcd (s125-encryption-at-rest)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s125-encryption-at-rest. Try the lab first.
cat > /etc/kubernetes/enc/enc.yaml <<'EOF'
apiVersion: apiserver.config.k8s.io/v1
kind: EncryptionConfiguration
resources:
- resources:
  - secrets
  providers:
  - aescbc:
      keys:
      - name: key1
        secret: 1BbIdaKxDQoN8OhI3fu9/MG5cF7O06h2iruumtYsdNK=
  - identity: {}
EOF
sed -i 's#    - --etcd-servers=https://127.0.0.1:2379#    - --etcd-servers=https://127.0.0.1:2379\n    - --encryption-provider-config=/etc/kubernetes/enc/enc.yaml#' /etc/kubernetes/manifests/kube-apiserver.yaml
sed -i 's#    volumeMounts:#    volumeMounts:\n    - mountPath: /etc/kubernetes/enc\n      name: enc\n      readOnly: true#' /etc/kubernetes/manifests/kube-apiserver.yaml
sed -i 's#  volumes:#  volumes:\n  - hostPath:\n      path: /etc/kubernetes/enc\n      type: DirectoryOrCreate\n    name: enc#' /etc/kubernetes/manifests/kube-apiserver.yaml
