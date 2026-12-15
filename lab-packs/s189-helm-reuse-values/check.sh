#!/usr/bin/env bash
# KubeDrill lab pack: Helm upgrade without losing the values you set (s189-helm-reuse-values)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Read the values the release was installed with'
chk 'Read the values the release was installed with' '[ "$(kubectl get svc/shop-web -n helm-lab -o jsonpath='\''{.spec.type}'\'' 2>/dev/null)" = '\''NodePort'\'' ]'
echo 'Task 2: Upgrade to image tag 1.26 keeping 3 replicas and the NodePort Service'
chk 'Upgrade to image tag 1.26 keeping 3 replicas and the NodePort Service' '[ "$(kubectl get deploy/shop-web -n helm-lab -o jsonpath='\''{.spec.template.spec.containers[0].image}'\'' 2>/dev/null)" = '\''nginx:1.26'\'' ] && [ "$(kubectl get deploy/shop-web -n helm-lab -o jsonpath='\''{.spec.replicas}'\'' 2>/dev/null)" = '\''3'\'' ] && [ "$(kubectl get svc/shop-web -n helm-lab -o jsonpath='\''{.spec.type}'\'' 2>/dev/null)" = '\''NodePort'\'' ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
