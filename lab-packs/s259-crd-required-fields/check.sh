#!/usr/bin/env bash
# KubeBreak lab pack: CRD accepts anything: add a required field and an enum (s259-crd-required-fields)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: The schema requires `schedule` and limits `kind` to two values'
chk 'The schema requires `schedule` and limits `kind` to two values' 'echo "$(kubectl get crd/backups.ops.example.io -o jsonpath='\''{.spec.versions[0].schema.openAPIV3Schema.properties.spec.required}'\'' 2>/dev/null)" | grep -Eq -- '\''schedule'\'' && echo "$(kubectl get crd/backups.ops.example.io -o jsonpath='\''{.spec.versions[0].schema.openAPIV3Schema.properties.spec.properties.kind.enum}'\'' 2>/dev/null)" | grep -Eq -- '\''incremental'\'''
echo 'Task 2: `bad.yaml` is rejected by a server-side dry run'
chk '`bad.yaml` is rejected by a server-side dry run' '{ o="$(kubectl apply --dry-run=server -f /home/student/bad.yaml --dry-run=server 2>&1)"; r=$?; [ $r -ne 0 ] && printf %s "$o" | grep -Eiq '\''schedule'\''; }'
echo 'Task 3: `good.yaml` is created'
chk '`good.yaml` is created' 'kubectl get backup/nightly -n default >/dev/null 2>&1'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
