#!/usr/bin/env bash
# KubeBreak lab pack: Two init containers in the wrong order (s261-init-order)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s261-init-order. Try the lab first.
kubectl patch deploy app -n boot --type=json -p '[{"op":"replace","path":"/spec/template/spec/initContainers","value":[{"name":"make-config","image":"busybox:1.36","command":["sh","-c","echo {} > /work/config.json"],"volumeMounts":[{"name":"work","mountPath":"/work"}]},{"name":"wait-config","image":"busybox:1.36","command":["sh","-c","cat /work/config.json"],"volumeMounts":[{"name":"work","mountPath":"/work"}]}]}]'
kubectl get deploy app -n boot -o jsonpath="{.spec.template.spec.initContainers[*].name}"
