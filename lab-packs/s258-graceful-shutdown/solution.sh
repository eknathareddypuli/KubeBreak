#!/usr/bin/env bash
# KubeBreak lab pack: Deploys drop requests: give pods time to drain (s258-graceful-shutdown)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s258-graceful-shutdown. Try the lab first.
kubectl patch deploy api -n ship --type=json -p '[{"op":"replace","path":"/spec/template/spec/terminationGracePeriodSeconds","value":30},{"op":"add","path":"/spec/template/spec/containers/0/lifecycle","value":{"preStop":{"exec":{"command":["sh","-c","sleep 10"]}}}}]'
kubectl rollout status deployment/api -n ship
