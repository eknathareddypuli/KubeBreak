#!/usr/bin/env bash
# KubeDrill lab pack: RBAC: a team lead may create bindings, but only for one role (s212-rbac-bind)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s212-rbac-bind. Try the lab first.
kubectl create rolebinding intern-view -n rbac-lab --clusterrole=view --user=intern --as team-lead
kubectl patch clusterrole lead-role --type=json -p '[{"op":"add","path":"/rules/-","value":{"apiGroups":["rbac.authorization.k8s.io"],"resources":["clusterroles"],"verbs":["bind"],"resourceNames":["view"]}}]'
kubectl create rolebinding intern-view -n rbac-lab --clusterrole=view --user=intern --as team-lead
kubectl get rolebinding -n rbac-lab
