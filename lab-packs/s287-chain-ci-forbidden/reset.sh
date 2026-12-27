#!/usr/bin/env bash
# KubeBreak lab pack: Chain: the CI account is forbidden to deploy (s287-chain-ci-forbidden)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace apps --ignore-not-found

