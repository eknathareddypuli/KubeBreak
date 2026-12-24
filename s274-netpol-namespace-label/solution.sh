#!/usr/bin/env bash
# KubeBreak lab pack: Works from one namespace, blocked from another: the label is missing (s274-netpol-namespace-label)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s274-netpol-namespace-label. Try the lab first.
kubectl label namespace web team=web
