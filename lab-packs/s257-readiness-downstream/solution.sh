#!/usr/bin/env bash
# KubeBreak lab pack: Every pod NotReady at once: the probe checks a dependency (s257-readiness-downstream)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s257-readiness-downstream. Try the lab first.
kubectl patch deploy gateway -n gate --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/readinessProbe/httpGet/path","value":"/"},{"op":"replace","path":"/spec/template/spec/containers/0/livenessProbe/httpGet/path","value":"/"}]'
kubectl rollout status deployment/gateway -n gate
