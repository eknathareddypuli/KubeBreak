#!/usr/bin/env bash
# KubeBreak lab pack: The agent pod comes back every time you delete it (s275-daemonset-comes-back)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s275-daemonset-comes-back. Try the lab first.
kubectl label node worker1 agent=yes
kubectl patch ds agent -n agents -p '{"spec":{"template":{"spec":{"nodeSelector":{"agent":"yes"}}}}}'
