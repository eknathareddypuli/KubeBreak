#!/usr/bin/env bash
# KubeDrill lab pack: Runtime alert: who spawned a shell in production? (s126-runtime-alert)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s126-runtime-alert. Try the lab first.
grep -i shell /var/log/falco/events.log
echo report-job-7c4 > $HOME/finding.txt
kubectl delete pod report-job-7c4 -n prod-r
kubectl patch deployment billing -n prod-r --type=json -p '[{"op":"add","path":"/spec/template/spec/containers/0/securityContext","value":{"readOnlyRootFilesystem":true}}]'
kubectl get pods -n prod-r
