#!/usr/bin/env bash
# KubeBreak lab pack: Volume node affinity conflict: the disk is on a different node (s199-pv-node-affinity)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Read why the pod is Pending'
chk 'Read why the pod is Pending' 'kubectl get pv/db-pv >/dev/null 2>&1'
echo 'Task 2: The PV targets `worker2`'
chk 'The PV targets `worker2`' '[ "$(kubectl get pv/db-pv -o jsonpath='\''{.spec.nodeAffinity.required.nodeSelectorTerms[0].matchExpressions[0].values[0]}'\'' 2>/dev/null)" = '\''worker2'\'' ]'
echo 'Task 3: Pod `db` Running on `worker2` with the claim Bound'
chk 'Pod `db` Running on `worker2` with the claim Bound' '[ "$(kubectl get pod/db -n pvaff-lab -o jsonpath='\''{.spec.nodeName}'\'' 2>/dev/null)" = '\''worker2'\'' ] && [ "$(kubectl get pvc/db-data -n pvaff-lab -o jsonpath='\''{.status.phase}'\'' 2>/dev/null)" = '\''Bound'\'' ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
