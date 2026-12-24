#!/usr/bin/env bash
# KubeBreak lab pack: Policy engine: write a policy that blocks the latest tag (s283-policy-write)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s283-policy-write. Try the lab first.
cp $HOME/policy/require-team-label.yaml $HOME/disallow-latest.yaml
sed -i s/require-team-label/disallow-latest-tag/ $HOME/disallow-latest.yaml
printf '    validate:\n      message: "no latest tag"\n      pattern:\n        spec:\n          containers:\n          - image: "!*:latest"\n' >> $HOME/disallow-latest.yaml
