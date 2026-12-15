#!/usr/bin/env bash
# KubeDrill lab pack: Falco: alert on unexpected outbound connections from containers (s196-falco-outbound)
# Generated from the same spec that powers the in-browser lab. Requires: kubectl + a local cluster (e.g. kind create cluster).
set -uo pipefail
# Spoiler: the reference solution for s196-falco-outbound. Try the lab first.
cat > $HOME/falco_outbound.yaml <<'EOF'
- rule: Unexpected outbound connection
  desc: A container opened a connection to an address outside the cluster
  condition: outbound and container and not fd.snet in (10.0.0.0/8, 127.0.0.0/8)
  output: outbound connection (container=%container.name proc=%proc.name dest=%fd.name)
  priority: NOTICE
EOF
