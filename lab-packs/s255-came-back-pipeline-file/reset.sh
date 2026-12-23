#!/usr/bin/env bash
# KubeBreak lab pack: It came back: the pipeline re-applies the stale manifest (s255-came-back-pipeline-file)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace pipe --ignore-not-found

