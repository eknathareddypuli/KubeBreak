#!/usr/bin/env bash
# KubeBreak lab pack: A memory-backed emptyDir with no ceiling (s262-emptydir-memory)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s262-emptydir-memory. Try the lab first.
kubectl patch deploy scratch -n cache --type=json -p '[{"op":"add","path":"/spec/template/spec/volumes/0/emptyDir/sizeLimit","value":"64Mi"}]'
kubectl set resources deployment/scratch --requests=memory=128Mi --limits=memory=256Mi -n cache
