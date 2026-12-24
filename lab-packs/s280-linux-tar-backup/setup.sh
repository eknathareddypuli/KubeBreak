#!/usr/bin/env bash
# KubeBreak lab pack: Linux: back up a folder with tar and restore one file (s280-linux-tar-backup)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Linux: back up a folder with tar and restore one file"
kubectl create namespace default --dry-run=client -o yaml | kubectl apply -f -


cat > '/srv/app/conf/app.conf' <<'KUBEBREAK_EOF'
mode=prod

KUBEBREAK_EOF
cat > '/srv/app/data/orders.db' <<'KUBEBREAK_EOF'
rows

KUBEBREAK_EOF
cat > '/restore/.keep' <<'KUBEBREAK_EOF'

KUBEBREAK_EOF
kubectl config set-context --current --namespace=default >/dev/null
echo "✔ Ready. Namespace: default. Read README.md, fix the cluster, then run ./check.sh"
