#!/usr/bin/env bash
# KubeBreak lab pack: CRD accepts anything: add a required field and an enum (s259-crd-required-fields)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s259-crd-required-fields. Try the lab first.
kubectl patch crd backups.ops.example.io --type=json -p '[{"op":"add","path":"/spec/versions/0/schema/openAPIV3Schema/properties/spec/required","value":["schedule"]},{"op":"add","path":"/spec/versions/0/schema/openAPIV3Schema/properties/spec/properties/kind/enum","value":["full","incremental"]}]'
kubectl apply --dry-run=server -f $HOME/bad.yaml
kubectl apply -f $HOME/good.yaml
