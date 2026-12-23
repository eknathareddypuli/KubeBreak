#!/usr/bin/env bash
# KubeBreak lab pack: It came back: the pipeline re-applies the stale manifest (s255-came-back-pipeline-file)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s255-came-back-pipeline-file. Try the lab first.
kubectl set image deployment/orders orders=nginx:1.25 -n pipe
