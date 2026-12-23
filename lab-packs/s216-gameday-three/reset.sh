#!/usr/bin/env bash
# KubeBreak lab pack: Game day: three independent faults in one namespace (s216-gameday-three)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace gameday --ignore-not-found

