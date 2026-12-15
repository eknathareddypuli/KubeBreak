#!/usr/bin/env bash
# KubeDrill lab pack: Topology spread: three pods stay Pending with free nodes (s198-topology-spread)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s198-topology-spread. Try the lab first.
kubectl get pods -n spread-lab -o wide
kubectl get events -n spread-lab --field-selector reason=FailedScheduling
kubectl patch deploy web -n spread-lab --type=json -p '[{"op":"replace","path":"/spec/template/spec/topologySpreadConstraints/0/whenUnsatisfiable","value":"ScheduleAnyway"}]'
kubectl rollout status deploy/web -n spread-lab
