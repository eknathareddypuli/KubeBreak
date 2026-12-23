#!/usr/bin/env bash
# KubeBreak lab pack: Symptom set: three pods Pending, three different causes (s229-pending-three-causes)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace triage-p --ignore-not-found

