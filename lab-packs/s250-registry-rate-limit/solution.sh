#!/usr/bin/env bash
# KubeBreak lab pack: Registry rate limit: three Deployments stuck on pulls (s250-registry-rate-limit)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s250-registry-rate-limit. Try the lab first.
kubectl create secret docker-registry hub-login --docker-server=https://index.docker.io/v1/ --docker-username=ci --docker-password=s3cret -n hub
kubectl patch serviceaccount default -n hub -p '{"imagePullSecrets":[{"name":"hub-login"}]}'
kubectl rollout restart deployment/api -n hub
kubectl rollout restart deployment/web -n hub
kubectl rollout restart deployment/jobs -n hub
