#!/usr/bin/env bash
# KubeBreak lab pack: Linux: answer questions from an access log (s281-linux-access-log)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Linux: answer questions from an access log"
kubectl create namespace default --dry-run=client -o yaml | kubectl apply -f -


cat > '/var/log/access.log' <<'KUBEBREAK_EOF'
10.0.0.1 GET /a 200
10.0.0.2 GET /b 500
10.0.0.3 POST /c 201
10.0.0.2 GET /b 500
10.0.0.4 GET /d 404
10.0.0.2 GET /b 500
10.0.0.5 GET /e 200

KUBEBREAK_EOF
kubectl config set-context --current --namespace=default >/dev/null
echo "✔ Ready. Namespace: default. Read README.md, fix the cluster, then run ./check.sh"
