#!/usr/bin/env bash
# KubeBreak lab pack: Debug sidecar cannot see the app process (s263-share-process-ns)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s263-share-process-ns. Try the lab first.
kubectl patch deploy web -n dbg -p '{"spec":{"template":{"spec":{"shareProcessNamespace":true}}}}'
