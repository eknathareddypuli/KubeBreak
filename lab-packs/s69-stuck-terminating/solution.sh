#!/usr/bin/env bash
# KubeDrill lab pack: Namespace stuck in Terminating (s69-stuck-terminating)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s69-stuck-terminating. Try the lab first.
kubectl get ns legacy -o yaml
kubectl get cm -n legacy
kubectl patch cm stuck -n legacy --type=merge -p '{"metadata":{"finalizers":null}}'
kubectl get ns
