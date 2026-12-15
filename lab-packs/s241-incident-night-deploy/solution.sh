#!/usr/bin/env bash
# KubeDrill lab pack: Incident: the night deploy that stalled (s241-incident-night-deploy)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s241-incident-night-deploy. Try the lab first.
kubectl rollout history deployment/api -n night
kubectl rollout undo deployment/api -n night
kubectl set image deployment/api api=nginx:1.26 -n night
kubectl rollout status deployment/api -n night
kubectl annotate deployment/api -n night kubernetes.io/change-cause="upgrade to nginx:1.26 after rolling back nginx:1.99-bad" --overwrite
