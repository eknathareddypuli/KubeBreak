#!/usr/bin/env bash
# KubeBreak lab pack: It came back: the release job re-applies the bad image (s253-came-back-source-of-truth)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s253-came-back-source-of-truth. Try the lab first.
kubectl set image deployment/orders orders=nginx:1.25 -n rel
