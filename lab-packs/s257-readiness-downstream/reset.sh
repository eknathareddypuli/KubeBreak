#!/usr/bin/env bash
# KubeBreak lab pack: Every pod NotReady at once: the probe checks a dependency (s257-readiness-downstream)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace gate --ignore-not-found

