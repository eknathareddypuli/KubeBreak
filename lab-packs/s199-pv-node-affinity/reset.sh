#!/usr/bin/env bash
# KubeBreak lab pack: Volume node affinity conflict: the disk is on a different node (s199-pv-node-affinity)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "Removing lab namespaces…"
kubectl delete namespace pvaff-lab --ignore-not-found

