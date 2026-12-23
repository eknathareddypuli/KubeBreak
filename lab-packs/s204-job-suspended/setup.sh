#!/usr/bin/env bash
# KubeBreak lab pack: The Job exists but never runs: suspended (s204-job-suspended)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: The Job exists but never runs: suspended"
kubectl create namespace jobs-lab --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: jobs-lab

KUBEBREAK_EOF
kubectl apply -f - <<'KUBEBREAK_EOF'
apiVersion: batch/v1
kind: Job
metadata:
  name: nightly-report
  namespace: jobs-lab
spec:
  suspend: true
  template:
    spec:
      restartPolicy: Never
      containers:
      - name: report
        image: busybox:1.36
        command: ["sh", "-c", "echo report generated"]

KUBEBREAK_EOF


kubectl config set-context --current --namespace=jobs-lab >/dev/null
echo "✔ Ready. Namespace: jobs-lab. Read README.md, fix the cluster, then run ./check.sh"
