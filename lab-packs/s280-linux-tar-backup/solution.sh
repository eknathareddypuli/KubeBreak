#!/usr/bin/env bash
# KubeBreak lab pack: Linux: back up a folder with tar and restore one file (s280-linux-tar-backup)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s280-linux-tar-backup. Try the lab first.
mkdir -p /backup
tar -czf /backup/app.tgz /srv/app
tar -tzf /backup/app.tgz
tar -xzf /backup/app.tgz -C /restore
