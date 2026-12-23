#!/usr/bin/env bash
# KubeBreak lab pack: Symptom set: three pods Pending, three different causes (s229-pending-three-causes)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s229-pending-three-causes. Try the lab first.
kubectl get pods -n triage-p
kubectl patch deploy ledger -n triage-p --type=json -p '[{"op":"remove","path":"/spec/template/spec/nodeSelector"}]'
kubectl patch deploy mailer -n triage-p --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/resources/requests/memory","value":"64Mi"}]'
kubectl delete pvc render-data -n triage-p --wait=false
printf 'apiVersion: v1\nkind: PersistentVolumeClaim\nmetadata:\n  name: render-data\n  namespace: triage-p\nspec:\n  accessModes: [ReadWriteOnce]\n  resources:\n    requests:\n      storage: 1Gi\n' | kubectl apply -f -
kubectl get pods -n triage-p
