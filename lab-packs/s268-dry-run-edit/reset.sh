#!/usr/bin/env bash
# KubeBreak lab pack: Generate YAML, edit it, apply it (s268-dry-run-edit)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace gen --ignore-not-found

