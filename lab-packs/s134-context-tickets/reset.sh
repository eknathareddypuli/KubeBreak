#!/usr/bin/env bash
# KubeBreak lab pack: Three tickets, three contexts: switch first, then act (s134-context-tickets)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace default --ignore-not-found

