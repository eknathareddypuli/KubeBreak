#!/usr/bin/env bash
# KubeDrill lab pack: Add a context, then do three jobs in three clusters (s239-add-context-then-work)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace default --ignore-not-found

