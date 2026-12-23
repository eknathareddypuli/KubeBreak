#!/usr/bin/env bash
# KubeBreak lab pack: Slow but not crashing: a CPU limit is throttling the API (s271-cpu-throttle)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s271-cpu-throttle. Try the lab first.
kubectl patch deploy api -n lat --type=json -p '[{"op":"remove","path":"/spec/template/spec/containers/0/resources/limits/cpu"},{"op":"replace","path":"/spec/template/spec/containers/0/resources/requests/cpu","value":"250m"}]'
