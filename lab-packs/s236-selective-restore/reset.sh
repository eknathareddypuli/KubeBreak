#!/usr/bin/env bash
# KubeBreak lab pack: Restore the one deleted object from last night's backup, not all of them (s236-selective-restore)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace ledger --ignore-not-found

