#!/usr/bin/env bash
# KubeDrill lab pack: Falco: alert on unexpected outbound connections from containers (s196-falco-outbound)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Falco: alert on unexpected outbound connections from containers"
kubectl create namespace default --dry-run=client -o yaml | kubectl apply -f -


cat > "$HOME/falco_outbound.yaml" <<'KUBEDRILL_EOF'
- rule: Outbound connection
  desc: network
  condition: evt.type = connect
  output: connection (%fd.name)
  priority: DEBUG

KUBEDRILL_EOF
kubectl config set-context --current --namespace=default >/dev/null
echo "✔ Ready. Namespace: default. Read README.md, fix the cluster, then run ./check.sh"
