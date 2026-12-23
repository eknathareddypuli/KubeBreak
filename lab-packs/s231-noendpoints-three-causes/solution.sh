#!/usr/bin/env bash
# KubeBreak lab pack: Symptom set: three Services answer nothing, three different causes (s231-noendpoints-three-causes)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s231-noendpoints-three-causes. Try the lab first.
kubectl get endpoints -n triage-s
kubectl patch svc shop -n triage-s --type=json -p '[{"op":"replace","path":"/spec/selector/app","value":"shop"}]'
kubectl patch svc blog -n triage-s --type=json -p '[{"op":"replace","path":"/spec/ports/0/targetPort","value":80}]'
kubectl patch deploy docs -n triage-s --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/readinessProbe/httpGet/path","value":"/"}]'
kubectl get endpoints -n triage-s
