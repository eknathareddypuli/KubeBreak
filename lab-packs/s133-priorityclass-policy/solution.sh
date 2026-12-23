#!/usr/bin/env bash
# KubeBreak lab pack: PriorityClass: a missing class and a batch job that evicts (s133-priorityclass-policy)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s133-priorityclass-policy. Try the lab first.
kubectl apply -f - <<'EOF'
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata:
  name: business-critical
value: 1000000
EOF
kubectl get pods -n shop-p -o wide
kubectl delete pc report-prio
kubectl apply -f - <<'EOF'
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata:
  name: report-prio
value: 50000
preemptionPolicy: Never
EOF
