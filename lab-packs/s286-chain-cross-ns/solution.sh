#!/usr/bin/env bash
# KubeBreak lab pack: Chain: reachable from one namespace, not from another (s286-chain-cross-ns)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s286-chain-cross-ns. Try the lab first.
kubectl label ns front team=frontend
kubectl exec tester -n front -- wget -qO- -T 3 api.back
