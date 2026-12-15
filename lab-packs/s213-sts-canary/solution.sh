#!/usr/bin/env bash
# KubeDrill lab pack: StatefulSet canary: update only the last pod (s213-sts-canary)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s213-sts-canary. Try the lab first.
kubectl patch sts web -n canary-lab --type=merge -p '{"spec":{"updateStrategy":{"type":"RollingUpdate","rollingUpdate":{"partition":3}},"template":{"spec":{"containers":[{"name":"web","image":"nginx:1.27-alpine"}]}}}}'
kubectl rollout status sts/web -n canary-lab
kubectl get pods -n canary-lab -o wide
