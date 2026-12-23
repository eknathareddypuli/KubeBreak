#!/usr/bin/env bash
# KubeBreak lab pack: `kubectl explain` treasure hunt (s267-explain-hunt)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s267-explain-hunt. Try the lab first.
kubectl explain pod.spec | grep -i dns
echo dnsPolicy > /root/a1.txt
kubectl explain deployment.spec.revisionHistoryLimit
echo 10 > /root/a2.txt
echo args > /root/a3.txt
