#!/usr/bin/env bash
# KubeBreak lab pack: Rotated the Secret, nothing changed: env versus volume, and a newline (s272-secret-env-vs-volume)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace creds --ignore-not-found

