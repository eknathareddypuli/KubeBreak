#!/usr/bin/env bash
# KubeBreak lab pack: Node auto-updates and a network setting: stage the rollout (s249-node-autoupdate-plan)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Node auto-updates and a network setting: stage the rollout"
kubectl create namespace ops --dry-run=client -o yaml | kubectl apply -f -


mkdir -p "$HOME/node-config"
cat > "$HOME/node-config/20auto-upgrades" <<'KUBEBREAK_EOF'
// Unattended-Upgrade is on: nodes patch and reboot on their own
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";

KUBEBREAK_EOF
mkdir -p "$HOME/node-config"
cat > "$HOME/node-config/networkd.conf" <<'KUBEBREAK_EOF'
[Network]
ManageForeignRoutes=yes

KUBEBREAK_EOF
kubectl config set-context --current --namespace=ops >/dev/null
echo "✔ Ready. Namespace: ops. Read README.md, fix the cluster, then run ./check.sh"
