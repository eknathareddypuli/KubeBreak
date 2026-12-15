#!/usr/bin/env bash
# KubeDrill lab pack: Namespace stuck in Terminating (s69-stuck-terminating)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace legacy --ignore-not-found

