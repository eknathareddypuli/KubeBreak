#!/usr/bin/env bash
# KubeBreak lab pack: Drain hangs on a StatefulSet: the budget allows zero disruptions (s277-pdb-statefulset-drain)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace data --ignore-not-found

