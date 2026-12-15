#!/usr/bin/env bash
# KubeDrill lab pack: The Job exists but never runs: suspended (s204-job-suspended)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s204-job-suspended. Try the lab first.
kubectl get jobs -n jobs-lab
kubectl describe job nightly-report -n jobs-lab
kubectl patch job nightly-report -n jobs-lab -p '{"spec":{"suspend":false}}'
kubectl get jobs -n jobs-lab
