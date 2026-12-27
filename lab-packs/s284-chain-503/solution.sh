#!/usr/bin/env bash
# KubeBreak lab pack: Chain: users get errors, three things are wrong (s284-chain-503)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s284-chain-503. Try the lab first.
kubectl patch svc web -n shop -p '{"spec":{"selector":{"app":"web"},"ports":[{"port":80,"targetPort":80}]}}'
kubectl patch deploy web -n shop -p '{"spec":{"template":{"spec":{"containers":[{"name":"web","readinessProbe":{"httpGet":{"path":"/","port":80}}}]}}}}'
kubectl exec tester -n shop -- wget -qO- -T 3 web
