#!/usr/bin/env bash
# KubeDrill lab pack: Harden the kubelet: no anonymous access, no AlwaysAllow, no read-only port (s190-kubelet-hardening)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Anonymous requests are off and webhook authentication is on'
chk 'Anonymous requests are off and webhook authentication is on' '[ -f '\''/var/lib/kubelet/config.yaml'\'' ] && grep -Eq -- '\''anonymous:\s*\n\s*enabled:\s*false'\'' '\''/var/lib/kubelet/config.yaml'\'' && [ -f '\''/var/lib/kubelet/config.yaml'\'' ] && grep -Eq -- '\''webhook:\s*\n\s*enabled:\s*true'\'' '\''/var/lib/kubelet/config.yaml'\'''
echo 'Task 2: Authorization is `Webhook` and the read-only port is closed'
chk 'Authorization is `Webhook` and the read-only port is closed' '[ -f '\''/var/lib/kubelet/config.yaml'\'' ] && grep -Eq -- '\''authorization:\s*\n\s*mode:\s*Webhook'\'' '\''/var/lib/kubelet/config.yaml'\'' && [ -f '\''/var/lib/kubelet/config.yaml'\'' ] && grep -Eq -- '\''readOnlyPort:\s*0\s*$'\'' '\''/var/lib/kubelet/config.yaml'\'''
echo 'Constraint: Keep the x509 client CA and the cluster DNS settings.'
chk 'Keep the x509 client CA and the cluster DNS settings.' '[ -f '\''/var/lib/kubelet/config.yaml'\'' ] && grep -Eq -- '\''clientCAFile: /etc/kubernetes/pki/ca\.crt'\'' '\''/var/lib/kubelet/config.yaml'\'' && [ -f '\''/var/lib/kubelet/config.yaml'\'' ] && grep -Eq -- '\''clusterDomain: cluster\.local'\'' '\''/var/lib/kubelet/config.yaml'\'''
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
