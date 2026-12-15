#!/usr/bin/env bash
# KubeDrill lab pack: Adapter pattern: expose legacy logs to a collector (s187-adapter-sidecar)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s187-adapter-sidecar. Try the lab first.
kubectl patch deploy legacy-app -n adapter-lab --type=json -p '[{"op":"add","path":"/spec/template/spec/containers/-","value":{"name":"exporter","image":"busybox:1.36","command":["sh","-c","tail -f /logs/app.log"],"volumeMounts":[{"name":"logs","mountPath":"/logs","readOnly":true}]}}]'
kubectl rollout status deploy/legacy-app -n adapter-lab
