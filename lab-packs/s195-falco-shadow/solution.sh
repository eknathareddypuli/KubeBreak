#!/usr/bin/env bash
# KubeDrill lab pack: Falco: alert when a container reads /etc/shadow (s195-falco-shadow)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s195-falco-shadow. Try the lab first.
cat > $HOME/falco_shadow.yaml <<'EOF'
- rule: Read shadow file in container
  desc: A process in a container opened a password hash file for reading
  condition: open_read and container and fd.name in (/etc/shadow, /etc/gshadow)
  output: shadow file read (container=%container.name proc=%proc.name user=%user.name file=%fd.name)
  priority: WARNING
EOF
