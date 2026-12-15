#!/usr/bin/env bash
# KubeDrill lab pack: Replace a long-lived token Secret with a projected token (s246-no-longlived-token)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s246-no-longlived-token. Try the lab first.
kubectl patch deploy deployer -n ci --type=json -p '[{"op":"replace","path":"/spec/template/spec/volumes","value":[{"name":"api-token","projected":{"sources":[{"serviceAccountToken":{"path":"token","expirationSeconds":3600}}]}}]}]'
kubectl get pods -n ci
