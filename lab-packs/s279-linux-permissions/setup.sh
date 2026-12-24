#!/usr/bin/env bash
# KubeBreak lab pack: Linux: shared folder, private key, runnable script (s279-linux-permissions)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Linux: shared folder, private key, runnable script"
kubectl create namespace default --dry-run=client -o yaml | kubectl apply -f -


cat > '/srv/shared/notes.txt' <<'KUBEBREAK_EOF'
hello

KUBEBREAK_EOF
cat > '/srv/keys/node.key' <<'KUBEBREAK_EOF'
KEY

KUBEBREAK_EOF
cat > '/srv/bin/backup.sh' <<'KUBEBREAK_EOF'
#!/bin/sh
echo backup

KUBEBREAK_EOF
kubectl config set-context --current --namespace=default >/dev/null
echo "✔ Ready. Namespace: default. Read README.md, fix the cluster, then run ./check.sh"
