# Incident: two workers down at once

> **Partly simulator-based.** This lab uses things a plain kind cluster cannot reproduce (node shell access, control-plane faults, or host files). Setup creates what it can; checks marked `simulator-only` always pass here, so rely on the task text and your own `kubectl` verification. Host files are written under `$HOME/`.

**Track:** CKA · **Level:** Expert · **Time:** 22 min · **Namespace:** `shop`

Incident rules: stabilise first, then fix root causes, change one thing at a time, and write down what you changed. **01:30.** `worker1` is NotReady after a reboot and `worker2` is under disk pressure. Only the control plane is healthy. Bring both workers back and get `web` (6 replicas) fully Ready.

## Tasks

1. **worker1: find the kubelet failure** — 
2. **worker1: kubelet running, node Ready** — 
3. **worker2: free disk safely** — 
4. **web fully Ready** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `ssh worker1 'journalctl -u kubelet'` names swap.
2. `ssh worker1 'sudo swapoff -a'`
</details>

<details><summary>Task 2 hints</summary>

1. `ssh worker1 'sudo systemctl restart kubelet'`
</details>

<details><summary>Task 3 hints</summary>

1. `ssh worker2 'df -h'`, `du -sh /var/log/*`
2. `ssh worker2 'sudo journalctl --vacuum-size=200M'`
</details>

<details><summary>Task 4 hints</summary>

1. `kubectl get pods -n shop -o wide`
</details>

<details><summary>Solution</summary>

```bash
ssh worker1 'journalctl -u kubelet'
ssh worker1 'sudo swapoff -a'
ssh worker1 'sudo systemctl restart kubelet'
ssh worker2 'df -h'
ssh worker2 'sudo journalctl --vacuum-size=200M'
kubectl get pods -n shop -o wide
```
</details>
