#!/usr/bin/env bash
# KubeBreak lab pack: Symptom set: three CrashLoopBackOff pods, three different causes (s230-crashloop-three-causes)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s230-crashloop-three-causes. Try the lab first.
kubectl get pods -n triage-c
kubectl patch deploy site -n triage-c --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/livenessProbe/httpGet/path","value":"/"}]'
kubectl set resources deploy/crunch -n triage-c --limits=memory=256Mi
kubectl patch deploy batcher -n triage-c --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/command","value":["sh","-c","sleep 3600"]}]'
kubectl get pods -n triage-c
