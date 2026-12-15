#!/usr/bin/env bash
# KubeDrill lab pack: Right-size requests from VPA-style recommendations (s87-rightsizing)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s87-rightsizing. Try the lab first.
kubectl get cm vpa-recommendation -n cost -o yaml
kubectl set resources deploy/api -n cost --requests=cpu=100m,memory=192Mi --limits=memory=384Mi
kubectl patch deploy api -n cost --type=json -p '[{"op":"remove","path":"/spec/template/spec/containers/0/resources/limits/cpu"}]'
kubectl get pods -n cost
