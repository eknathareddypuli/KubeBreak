#!/usr/bin/env bash
# KubeBreak lab pack: Linux: find the log files and count the errors (s278-linux-find-logs)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
echo "▶ Setting up lab: Linux: find the log files and count the errors"
kubectl create namespace default --dry-run=client -o yaml | kubectl apply -f -


cat > '/srv/app/logs/web.log' <<'KUBEBREAK_EOF'
2026-12-01 INFO start
ERROR disk slow
INFO ok
ERROR retry failed
ERROR timeout

KUBEBREAK_EOF
cat > '/srv/app/logs/db/db.log' <<'KUBEBREAK_EOF'
2026-12-01 INFO start
ERROR disk slow
INFO ok
ERROR retry failed
INFO bye

KUBEBREAK_EOF
cat > '/srv/app/logs/old/web.log.1' <<'KUBEBREAK_EOF'
2026-12-01 INFO start
ERROR disk slow
INFO ok
ERROR retry failed
ERROR timeout

KUBEBREAK_EOF
cat > '/srv/app/README.txt' <<'KUBEBREAK_EOF'
notes

KUBEBREAK_EOF
cat > '/srv/app/conf/app.conf' <<'KUBEBREAK_EOF'
mode=prod

KUBEBREAK_EOF
kubectl config set-context --current --namespace=default >/dev/null
echo "✔ Ready. Namespace: default. Read README.md, fix the cluster, then run ./check.sh"
