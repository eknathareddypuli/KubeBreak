#!/usr/bin/env bash
# KubeBreak lab pack: Chain: a rollout that fails three different ways (s285-chain-rollout)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: The image tag exists'
chk 'The image tag exists' '[ "$(kubectl get deploy/api -n launch -o jsonpath='\''{.spec.template.spec.containers[0].image}'\'' 2>/dev/null)" = '\''nginx:1.25'\'' ]'
echo 'Task 2: The ConfigMap has the key the Pod asks for'
chk 'The ConfigMap has the key the Pod asks for' '[ "$(kubectl get cm/api-config -n launch -o jsonpath='\''{.data.LEVEL}'\'' 2>/dev/null)" = '\''info'\'' ]'
echo 'Task 3: The CPU request fits a node'
chk 'The CPU request fits a node' 'echo "$(kubectl get deploy/api -n launch -o jsonpath='\''{.spec.template.spec.containers[0].resources.requests.cpu}'\'' 2>/dev/null)" | awk -v k=cpu -v mn=1 -v mx=500 '\''{v=$1; if(v==""){exit 1} if(k=="cpu"){ if(v ~ /m$/){n=v+0}else{n=v*1000} } else if(k=="mem"){ n=v+0; if(match(v,/[A-Za-z]+$/)){u=substr(v,RSTART); if(u=="Ki")n=n/1024; else if(u=="Gi")n=n*1024; else if(u=="K")n=n*1000/1048576; else if(u=="M")n=n*1000000/1048576; else if(u=="G")n=n*1e9/1048576} else {n=n/1048576} } else {n=v+0} ok=1; if(mn!="" && n<mn+0)ok=0; if(mx!="" && n>mx+0)ok=0; exit ok?0:1}'\'''
echo 'Task 4: Two Pods are Ready'
chk 'Two Pods are Ready' '[ "$(kubectl get pods -n launch -l app=api -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 2 ]'
echo 'Constraint: The Deployment keeps 2 replicas and uses the `nginx` image.'
chk 'The Deployment keeps 2 replicas and uses the `nginx` image.' '[ "$(kubectl get deploy/api -n launch -o jsonpath='\''{.spec.replicas}'\'' 2>/dev/null)" = '\''2'\'' ] && echo "$(kubectl get deploy/api -n launch -o jsonpath='\''{.spec.template.spec.containers[0].image}'\'' 2>/dev/null)" | grep -Eq -- '\''^nginx:'\'''
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
