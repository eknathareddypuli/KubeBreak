#!/usr/bin/env bash
# KubeBreak lab pack: New pods stay Pending and there are no events at all (s173-scheduler-down)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace sched-lab --ignore-not-found

