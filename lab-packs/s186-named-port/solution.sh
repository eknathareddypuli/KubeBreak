#!/usr/bin/env bash
# KubeDrill lab pack: Service targetPort by name: no endpoints (s186-named-port)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s186-named-port. Try the lab first.
kubectl get ep api -n port-lab
kubectl get pods -n port-lab -o jsonpath='{.items[0].spec.containers[0].ports}'
kubectl patch svc api -n port-lab -p '{"spec":{"ports":[{"port":80,"targetPort":"web"}]}}'
kubectl get ep api -n port-lab -o wide
