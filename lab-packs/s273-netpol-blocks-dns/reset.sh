#!/usr/bin/env bash
# KubeBreak lab pack: Locked down and now nothing resolves: egress without DNS (s273-netpol-blocks-dns)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace dnsx --ignore-not-found

