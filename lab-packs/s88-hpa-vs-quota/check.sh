#!/usr/bin/env bash
# KubeBreak lab pack: HPA wants 6 replicas, the quota allows 4 (s88-hpa-vs-quota)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Find the blocker'
chk 'Find the blocker' 'kubectl get resourcequota/team-budget -n team >/dev/null 2>&1'
echo 'Task 2: Raise the pod quota to at least 10'
chk 'Raise the pod quota to at least 10' 'echo "$(kubectl get resourcequota/team-budget -n team -o jsonpath='\''{.spec.hard.pods}'\'' 2>/dev/null)" | awk -v k=num -v mn=10 -v mx="" '\''{v=$1; if(v==""){exit 1} if(k=="cpu"){ if(v ~ /m$/){n=v+0}else{n=v*1000} } else if(k=="mem"){ n=v+0; if(match(v,/[A-Za-z]+$/)){u=substr(v,RSTART); if(u=="Ki")n=n/1024; else if(u=="Gi")n=n*1024; else if(u=="K")n=n*1000/1048576; else if(u=="M")n=n*1000000/1048576; else if(u=="G")n=n*1e9/1048576} else {n=n/1048576} } else {n=v+0} ok=1; if(mn!="" && n<mn+0)ok=0; if(mx!="" && n>mx+0)ok=0; exit ok?0:1}'\'''
echo 'Task 3: HPA untouched, 6 pods Ready, no quota errors'
chk 'HPA untouched, 6 pods Ready, no quota errors' '[ "$(kubectl get hpa/web -n team -o jsonpath='\''{.spec.minReplicas}'\'' 2>/dev/null)" = '\''6'\'' ] && [ "$(kubectl get pods -n team -l app=web -o jsonpath='\''{range .items[*]}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}'\'' 2>/dev/null | grep -c "Running true")" -ge 6 ] && ! kubectl get events -n team 2>/dev/null | grep -qi "exceeded quota"'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
