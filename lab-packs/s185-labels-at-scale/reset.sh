#!/usr/bin/env bash
# KubeBreak lab pack: Label, annotate and select at scale (s185-labels-at-scale)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace lbl-lab --ignore-not-found

