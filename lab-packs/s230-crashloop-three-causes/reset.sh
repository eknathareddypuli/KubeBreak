#!/usr/bin/env bash
# KubeBreak lab pack: Symptom set: three CrashLoopBackOff pods, three different causes (s230-crashloop-three-causes)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace triage-c --ignore-not-found

