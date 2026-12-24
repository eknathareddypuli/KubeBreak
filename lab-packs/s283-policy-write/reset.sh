#!/usr/bin/env bash
# KubeBreak lab pack: Policy engine: write a policy that blocks the latest tag (s283-policy-write)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace default --ignore-not-found

