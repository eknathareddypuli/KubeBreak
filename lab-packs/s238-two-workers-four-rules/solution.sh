#!/usr/bin/env bash
# KubeDrill lab pack: Two workers, one taint, one rule too strict: get everything running (s238-two-workers-four-rules)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s238-two-workers-four-rules. Try the lab first.
kubectl get ds agent -n fleet
kubectl get pods -n fleet -o wide
kubectl patch ds agent -n fleet --type=json -p '[{"op":"add","path":"/spec/template/spec/tolerations","value":[{"key":"team","operator":"Equal","value":"data","effect":"NoSchedule"}]}]'
kubectl patch deploy web -n fleet --type=json -p '[{"op":"replace","path":"/spec/template/spec/affinity","value":{"podAntiAffinity":{"preferredDuringSchedulingIgnoredDuringExecution":[{"weight":100,"podAffinityTerm":{"labelSelector":{"matchLabels":{"app":"web"}},"topologyKey":"kubernetes.io/hostname"}}]}}}]'
kubectl get pods -n fleet -o wide
