#!/usr/bin/env bash
# KubeBreak lab pack: Mixed five: small tasks, one clock (s269-exam-mixed-five)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace mix --ignore-not-found

