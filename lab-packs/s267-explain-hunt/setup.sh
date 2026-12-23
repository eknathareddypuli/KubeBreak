#!/usr/bin/env bash
# KubeBreak lab pack: `kubectl explain` treasure hunt (s267-explain-hunt)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: `kubectl explain` treasure hunt"
kubectl create namespace default --dry-run=client -o yaml | kubectl apply -f -



kubectl config set-context --current --namespace=default >/dev/null
echo "✔ Ready. Namespace: default. Read README.md, fix the cluster, then run ./check.sh"
