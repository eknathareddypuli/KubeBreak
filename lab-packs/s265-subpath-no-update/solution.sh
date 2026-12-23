#!/usr/bin/env bash
# KubeBreak lab pack: The ConfigMap changed but the app still sees the old file (s265-subpath-no-update)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s265-subpath-no-update. Try the lab first.
kubectl patch deploy web -n conf --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/volumeMounts/0","value":{"name":"cfg","mountPath":"/etc/site"}}]'
