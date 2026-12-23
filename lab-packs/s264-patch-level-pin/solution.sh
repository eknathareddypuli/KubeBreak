#!/usr/bin/env bash
# KubeBreak lab pack: Floating tag: two nodes, two builds (s264-patch-level-pin)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s264-patch-level-pin. Try the lab first.
kubectl set image deployment/site site=nginx:1.25.3 -n tags
