# Node under disk pressure: pods being evicted

> **Partly simulator-based.** This lab uses things a plain kind cluster cannot reproduce (node shell access, control-plane faults, or host files). Setup creates what it can; checks marked `simulator-only` always pass here, so rely on the task text and your own `kubectl` verification. Host files are written under `$HOME/`.

**Track:** CKA · **Level:** Intermediate · **Time:** 10 min · **Namespace:** `shop`

Pods on `worker1` keep getting **Evicted** and the node carries a `disk-pressure` taint. Find what is eating the disk and free space safely — without deleting container or kubelet data.

## Tasks

1. **Confirm the cause on the node** — 
2. **Free the space the safe way** — 
3. **Pods running again** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl describe node worker1` — Conditions.
2. `ssh worker1 'df -h'` and `ssh worker1 'du -sh /var/log/*'`.
</details>

<details><summary>Task 2 hints</summary>

1. The journal is the big one.
2. `ssh worker1 'sudo journalctl --vacuum-size=200M'`
</details>

<details><summary>Task 3 hints</summary>

1. `kubectl get pods -n shop -o wide`
2. Evicted pods stay listed; the Deployment has replaced them.
</details>

<details><summary>Solution</summary>

```bash
kubectl describe node worker1
ssh worker1 'df -h'
ssh worker1 'du -sh /var/log/*'
ssh worker1 'sudo journalctl --vacuum-size=200M'
kubectl get pods -n shop
```
</details>
