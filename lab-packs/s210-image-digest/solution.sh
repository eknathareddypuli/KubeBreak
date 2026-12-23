#!/usr/bin/env bash
# KubeBreak lab pack: Digest pinning: one image reference is malformed (s210-image-digest)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s210-image-digest. Try the lab first.
kubectl get pods -n supply-lab
cat /root/release/digests.txt
kubectl set image deploy/api api=nginx@sha256:a1b2c3d4e5f60718a1b2c3d4e5f60718a1b2c3d4e5f60718a1b2c3d4e5f60718 -n supply-lab
kubectl set image deploy/worker worker=nginx@sha256:0f1e2d3c4b5a69780f1e2d3c4b5a69780f1e2d3c4b5a69780f1e2d3c4b5a6978 -n supply-lab
kubectl get pods -n supply-lab
