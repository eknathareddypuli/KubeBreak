# Falco: alert on unexpected outbound connections from containers

**Track:** CKS · **Level:** Advanced · **Time:** 12 min · **Namespace:** `default`

The rule in `/home/student/falco_outbound.yaml` matches every `connect` event on the host, priority `DEBUG`. Make it useful: alert only for **outbound** connections made by a process inside a container to an address that is **not** in the cluster and not the loopback, with the container, process and destination in the output, at `NOTICE` or higher.

## Tasks

1. **Condition: outbound, in a container, not to the cluster or loopback** — 
2. **Output names container, process and destination; priority NOTICE or higher** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. Use `outbound and container`.
2. Exclude with `not fd.snet in (10.0.0.0/8, 127.0.0.0/8)` or `not fd.sip.name = localhost`-style clauses: it must contain a `not`.
</details>

<details><summary>Task 2 hints</summary>

1. `%container.name`, `%proc.name`, `%fd.name`.
</details>

<details><summary>Solution</summary>

```bash
cat > /home/student/falco_outbound.yaml <<'EOF'
- rule: Unexpected outbound connection
  desc: A container opened a connection to an address outside the cluster
  condition: outbound and container and not fd.snet in (10.0.0.0/8, 127.0.0.0/8)
  output: outbound connection (container=%container.name proc=%proc.name dest=%fd.name)
  priority: NOTICE
EOF
```
</details>
