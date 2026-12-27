#!/usr/bin/env bash
# KubeBreak lab pack: Chain: users get errors, three things are wrong (s284-chain-503)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: The Service selects the `web` Pods'
chk 'The Service selects the `web` Pods' '[ "$(kubectl get svc/web -n shop -o jsonpath='\''{.spec.selector.app}'\'' 2>/dev/null)" = '\''web'\'' ]'
echo 'Task 2: The Service sends traffic to the port nginx listens on'
chk 'The Service sends traffic to the port nginx listens on' '[ "$(kubectl get svc/web -n shop -o jsonpath='\''{.spec.ports[0].targetPort}'\'' 2>/dev/null)" = '\''80'\'' ]'
echo 'Task 3: Both Pods are Ready'
chk 'Both Pods are Ready' '[ "$(kubectl get pods -n shop -l app=web -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 2 ]'
echo 'Task 4: `tester` reaches `web` through the Service'
chk '`tester` reaches `web` through the Service' 'kubectl exec -n shop tester -- wget -qO- -T 3 web:80 >/dev/null 2>&1'
echo 'Constraint: Keep two replicas and the image `nginx:1.25`.'
chk 'Keep two replicas and the image `nginx:1.25`.' '[ "$(kubectl get deploy/web -n shop -o jsonpath='\''{.spec.replicas}'\'' 2>/dev/null)" = '\''2'\'' ] && [ "$(kubectl get deploy/web -n shop -o jsonpath='\''{.spec.template.spec.containers[0].image}'\'' 2>/dev/null)" = '\''nginx:1.25'\'' ]'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
