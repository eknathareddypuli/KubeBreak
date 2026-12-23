#!/usr/bin/env bash
# KubeBreak lab pack: Kubelet config: anonymous access, AlwaysAllow and the read-only port (s223-kubelet-hardening)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
pass=0; fail=0
chk() { # $1=task title, rest = condition
  local title="$1"; shift
  if eval "$@"; then echo "  ✔ $title"; pass=$((pass+1)); else echo "  ✘ $title"; fail=$((fail+1)); fi
}
sleep 1
echo 'Task 1: Anonymous authentication is off'
chk 'Anonymous authentication is off' '[ -f "$HOME/kubelet-config.yaml" ] && grep -Eq -- '\''anonymous:\s*\n\s*enabled: false'\'' "$HOME/kubelet-config.yaml"'
echo 'Task 2: Authorization mode is Webhook'
chk 'Authorization mode is Webhook' '[ -f "$HOME/kubelet-config.yaml" ] && grep -Eq -- '\''mode: Webhook'\'' "$HOME/kubelet-config.yaml" && [ -f "$HOME/kubelet-config.yaml" ] && ! grep -Eq -- '\''AlwaysAllow'\'' "$HOME/kubelet-config.yaml"'
echo 'Task 3: Read-only port is closed and nothing else changed'
chk 'Read-only port is closed and nothing else changed' '[ -f "$HOME/kubelet-config.yaml" ] && grep -Eq -- '\''readOnlyPort: 0'\'' "$HOME/kubelet-config.yaml" && [ -f "$HOME/kubelet-config.yaml" ] && grep -Eq -- '\''clientCAFile: /etc/kubernetes/pki/ca.crt'\'' "$HOME/kubelet-config.yaml" && [ -f "$HOME/kubelet-config.yaml" ] && grep -Eq -- '\''cgroupDriver: systemd'\'' "$HOME/kubelet-config.yaml"'
echo; echo "Result: $pass passed, $fail failed"; [ "$fail" -eq 0 ] && echo "🎉 Lab complete!"; exit $fail
