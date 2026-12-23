#!/usr/bin/env bash
# KubeBreak lab pack: Game day: five independent faults in the bazaar (s227-gameday-five)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s227-gameday-five. Try the lab first.
kubectl get pods -n bazaar
kubectl patch netpol frontend-lockdown -n bazaar --type=merge -p '{"spec":{"ingress":[{"from":[{"podSelector":{"matchLabels":{"run":"tester"}}}]}]}}'
kubectl patch svc cart -n bazaar --type=json -p '[{"op":"replace","path":"/spec/selector/app","value":"cart"}]'
kubectl patch deploy orders -n bazaar --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/resources/requests/memory","value":"64Mi"}]'
kubectl create secret generic mailer-secret -n bazaar --from-literal=API_KEY=demo-key
kubectl set image deploy/search search=nginx:1.25 -n bazaar
kubectl get pods -n bazaar
