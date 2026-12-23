#!/usr/bin/env bash
# KubeBreak lab pack: Pod refuses to start: runAsNonRoot with an image that runs as root (s219-runasnonroot)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s219-runasnonroot. Try the lab first.
kubectl get events -n hardened
kubectl patch deploy web -n hardened -p '{"spec":{"template":{"spec":{"securityContext":{"runAsNonRoot":true,"runAsUser":10001},"containers":[{"name":"web","securityContext":{"capabilities":{"drop":["ALL"]}}}]}}}}'
kubectl get pods -n hardened
