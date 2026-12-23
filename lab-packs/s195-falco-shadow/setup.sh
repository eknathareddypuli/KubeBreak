#!/usr/bin/env bash
# KubeBreak lab pack: Falco: alert when a container reads /etc/shadow (s195-falco-shadow)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Falco: alert when a container reads /etc/shadow"
kubectl create namespace default --dry-run=client -o yaml | kubectl apply -f -


cat > "$HOME/falco_shadow.yaml" <<'KUBEBREAK_EOF'
- rule: Read sensitive file
  desc: some file was read
  condition: open_read and fd.name startswith /etc
  output: file read (file=%fd.name)
  priority: INFO

KUBEBREAK_EOF
kubectl config set-context --current --namespace=default >/dev/null
echo "✔ Ready. Namespace: default. Read README.md, fix the cluster, then run ./check.sh"
