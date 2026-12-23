#!/usr/bin/env bash
# KubeBreak lab pack: Pods will not create: dead admission webhook (s72-dead-webhook)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace shop --ignore-not-found

