#!/usr/bin/env bash
# KubeDrill lab pack: Symptom set: three CreateContainerConfigError pods, three different causes (s232-configerror-three-causes)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace triage-k --ignore-not-found

