#!/usr/bin/env bash
# KubeDrill lab pack: Delete the staging job — not the production one (s90-wrong-context)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s90-wrong-context. Try the lab first.
kubectl config current-context
kubectl --context staging delete deploy batch-import
kubectl get deploy -n prod-app
