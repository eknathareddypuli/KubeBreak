#!/usr/bin/env bash
# KubeBreak lab pack: Helm upgrade without losing the values you set (s189-helm-reuse-values)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s189-helm-reuse-values. Try the lab first.
helm get values shop -n helm-lab
helm upgrade shop kd/web -n helm-lab --reuse-values --set image.tag=1.26
helm history shop -n helm-lab
