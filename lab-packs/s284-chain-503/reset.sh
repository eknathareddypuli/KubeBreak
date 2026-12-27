#!/usr/bin/env bash
# KubeBreak lab pack: Chain: users get errors, three things are wrong (s284-chain-503)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace shop --ignore-not-found

