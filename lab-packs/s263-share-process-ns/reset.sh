#!/usr/bin/env bash
# KubeBreak lab pack: Debug sidecar cannot see the app process (s263-share-process-ns)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace dbg --ignore-not-found

