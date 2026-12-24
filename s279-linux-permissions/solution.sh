#!/usr/bin/env bash
# KubeBreak lab pack: Linux: shared folder, private key, runnable script (s279-linux-permissions)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s279-linux-permissions. Try the lab first.
chown root:deploy /srv/shared
chmod 770 /srv/shared
chmod 600 /srv/keys/node.key
chmod 750 /srv/bin/backup.sh
