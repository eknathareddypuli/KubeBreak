#!/usr/bin/env bash
# KubeDrill lab pack: Label, annotate and select at scale (s185-labels-at-scale)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s185-labels-at-scale. Try the lab first.
kubectl get pods -n lbl-lab --show-labels
kubectl label pods -l env=prod team=payments -n lbl-lab
kubectl label pods -l env=prod legacy- -n lbl-lab
kubectl annotate pods -l env=prod owner=payments-oncall -n lbl-lab
