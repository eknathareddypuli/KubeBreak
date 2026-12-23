#!/usr/bin/env bash
# KubeBreak lab pack: Game day: five independent faults in the bazaar (s227-gameday-five)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace bazaar --ignore-not-found

