#!/usr/bin/env bash
# KubeBreak lab pack: Node auto-updates and a network setting: stage the rollout (s249-node-autoupdate-plan)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s249-node-autoupdate-plan. Try the lab first.
sed -i 's/Unattended-Upgrade "1"/Unattended-Upgrade "0"/' $HOME/node-config/20auto-upgrades
sed -i 's/ManageForeignRoutes=yes/ManageForeignRoutes=no/' $HOME/node-config/networkd.conf
kubectl label node worker1 upgrade-wave=1
kubectl label node worker2 upgrade-wave=2
