#!/usr/bin/env bash
# KubeBreak lab pack: Chain: the CI account is forbidden to deploy (s287-chain-ci-forbidden)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s287-chain-ci-forbidden. Try the lab first.
kubectl create role deployer -n apps --verb=create,get,list --resource=deployments.apps
kubectl create rolebinding deployer-binding -n apps --role=deployer --serviceaccount=ci:ci-bot
kubectl delete rolebinding deployer-binding -n ci
kubectl auth can-i create deployments --as=system:serviceaccount:ci:ci-bot -n apps
