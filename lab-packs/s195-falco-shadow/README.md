# Falco: alert when a container reads /etc/shadow

**Track:** CKS · **Level:** Advanced · **Time:** 12 min · **Namespace:** `default`

The rule in `/home/student/falco_shadow.yaml` fires on any read under `/etc` (hundreds of alerts a minute) and its priority is `INFO`. Rewrite it so it fires only when a process **inside a container** opens `/etc/shadow` or `/etc/gshadow` for reading, names the container, the process and the user in the output, and has priority `WARNING` or higher.

## Tasks

1. **The condition is a container read of the two shadow files only** — 
2. **The alert names container, process and user, at WARNING or higher** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `condition:` should contain `open_read`, `container` and `fd.name in (/etc/shadow, /etc/gshadow)`.
2. Remove the `startswith /etc` clause.
</details>

<details><summary>Task 2 hints</summary>

1. Fields: `%container.name`, `%proc.name`, `%user.name`.
2. Priorities: DEBUG INFO NOTICE WARNING ERROR CRITICAL ALERT EMERGENCY.
</details>

<details><summary>Solution</summary>

```bash
cat > /home/student/falco_shadow.yaml <<'EOF'
- rule: Read shadow file in container
  desc: A process in a container opened a password hash file for reading
  condition: open_read and container and fd.name in (/etc/shadow, /etc/gshadow)
  output: shadow file read (container=%container.name proc=%proc.name user=%user.name file=%fd.name)
  priority: WARNING
EOF
```
</details>
