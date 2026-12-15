#!/usr/bin/env bash
# KubeDrill lab pack: Game day: three independent faults in one namespace (s216-gameday-three)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s216-gameday-three. Try the lab first.
kubectl get pods -n gameday
kubectl set image deploy/web web=nginx:1.25 -n gameday
kubectl patch svc api -n gameday --type=json -p '[{"op":"replace","path":"/spec/ports/0/targetPort","value":80}]'
kubectl patch deploy worker -n gameday --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/env/0/valueFrom/configMapKeyRef/key","value":"Mode"}]'
kubectl get pods -n gameday
