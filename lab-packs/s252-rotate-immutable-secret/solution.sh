#!/usr/bin/env bash
# KubeDrill lab pack: Rotate an immutable Secret by name (v1 → v2) (s252-rotate-immutable-secret)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s252-rotate-immutable-secret. Try the lab first.
kubectl create secret generic db-v2 --from-literal=password=n3w-pass -n vault
kubectl patch secret db-v2 -n vault -p '{"immutable":true}'
kubectl patch deploy api -n vault --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/env/0/valueFrom/secretKeyRef/name","value":"db-v2"}]'
kubectl rollout status deployment/api -n vault
