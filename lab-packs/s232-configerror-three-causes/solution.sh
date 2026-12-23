#!/usr/bin/env bash
# KubeBreak lab pack: Symptom set: three CreateContainerConfigError pods, three different causes (s232-configerror-three-causes)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s232-configerror-three-causes. Try the lab first.
kubectl get pods -n triage-k
kubectl create configmap front-config -n triage-k --from-literal=MODE=prod
kubectl create secret generic jobs-secret -n triage-k --from-literal=TOKEN=abc123 --from-literal=API_KEY=demo-key --dry-run=client -o yaml | kubectl apply -f -
kubectl patch deploy mail -n triage-k --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/env/0/valueFrom/configMapKeyRef/key","value":"smtp_host"}]'
kubectl get pods -n triage-k
