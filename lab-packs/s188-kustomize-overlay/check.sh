#!/usr/bin/env bash
# KubeBreak lab pack: Kustomize: a prod overlay with a patch and a generated ConfigMap (s188-kustomize-overlay)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Write the prod overlay'
chk 'Write the prod overlay' '[ -f '\''/root/app/prod/kustomization.yaml'\'' ] && grep -Eq -- '\''configMapGenerator'\'' '\''/root/app/prod/kustomization.yaml'\'' && [ -f '\''/root/app/base/deployment.yaml'\'' ] && ! grep -Eq -- '\''replicas: 3'\'' '\''/root/app/base/deployment.yaml'\'''
echo 'Task 2: Apply it: `prod-web` runs 3 Ready replicas on `nginx:1.25`'
chk 'Apply it: `prod-web` runs 3 Ready replicas on `nginx:1.25`' '[ "$(kubectl get pods -n kust-lab -l app=web -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 3 ] && [ "$(kubectl get deploy/prod-web -n kust-lab -o jsonpath='\''{.spec.template.spec.containers[0].image}'\'' 2>/dev/null)" = '\''nginx:1.25'\'' ] && [ "$(kubectl get deploy/prod-web -n kust-lab -o jsonpath='\''{.spec.template.metadata.labels.tier}'\'' 2>/dev/null)" = '\''frontend'\'' ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
