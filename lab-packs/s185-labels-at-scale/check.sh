#!/usr/bin/env bash
# KubeDrill lab pack: Label, annotate and select at scale (s185-labels-at-scale)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Every prod pod has `team=payments`'
chk 'Every prod pod has `team=payments`' '[ "$(kubectl get pods -n lbl-lab -l env=prod,team=payments --no-headers 2>/dev/null | wc -l)" -ge 4 ]'
echo 'Task 2: No prod pod has the `legacy` label any more'
chk 'No prod pod has the `legacy` label any more' '[ "$(kubectl get pods -n lbl-lab -l env=prod,legacy --no-headers 2>/dev/null | wc -l)" -ge 0 ] && [ "$(kubectl get pods -n lbl-lab -l env=prod,legacy --no-headers 2>/dev/null | wc -l)" -le 0 ]'
echo 'Task 3: Every prod pod is annotated `owner=payments-oncall`'
chk 'Every prod pod is annotated `owner=payments-oncall`' '[ "$(kubectl get pod/prod-1 -n lbl-lab -o jsonpath='\''{.metadata.annotations.owner}'\'' 2>/dev/null)" = '\''payments-oncall'\'' ] && [ "$(kubectl get pod/prod-4 -n lbl-lab -o jsonpath='\''{.metadata.annotations.owner}'\'' 2>/dev/null)" = '\''payments-oncall'\'' ]'
echo 'Constraint: The `env=dev` pods must keep their labels and annotations.'
chk 'The `env=dev` pods must keep their labels and annotations.' '[ "$(kubectl get pod/dev-1 -n lbl-lab -o jsonpath='\''{.metadata.labels.legacy}'\'' 2>/dev/null)" = '\''true'\'' ] && [ "$(kubectl get pods -n lbl-lab -l env=dev,team=payments --no-headers 2>/dev/null | wc -l)" -ge 0 ] && [ "$(kubectl get pods -n lbl-lab -l env=dev,team=payments --no-headers 2>/dev/null | wc -l)" -le 0 ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
