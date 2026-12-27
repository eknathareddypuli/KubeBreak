#!/usr/bin/env bash
# KubeBreak lab pack: Chain: a rollout that fails three different ways (s285-chain-rollout)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s285-chain-rollout. Try the lab first.
kubectl set image deploy/api api=nginx:1.25 -n launch
kubectl patch cm api-config -n launch -p '{"data":{"LEVEL":"info"}}'
kubectl set resources deploy/api -n launch --requests=cpu=100m
kubectl rollout status deploy/api -n launch
