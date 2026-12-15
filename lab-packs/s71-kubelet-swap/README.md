# Kubelet crash-loops after a reboot

> **Partly simulator-based.** This lab uses things a plain kind cluster cannot reproduce (node shell access, control-plane faults, or host files). Setup creates what it can; checks marked `simulator-only` always pass here, so rely on the task text and your own `kubectl` verification. Host files are written under `$HOME/`.

**Track:** CKA · **Level:** Advanced · **Time:** 12 min · **Namespace:** `shop`

`worker1` was rebooted for patching and never came back Ready. Restarting the kubelet does nothing — it dies again in seconds. Read its logs on the node and fix the root cause.

## Tasks

1. **Read the kubelet logs on worker1** — 
2. **Turn swap off** — 
3. **Restart the kubelet; node Ready** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `ssh worker1 'journalctl -u kubelet'`
2. `ssh worker1 'sudo systemctl status kubelet'` shows auto-restart.
3. The error names the cause.
</details>

<details><summary>Task 2 hints</summary>

1. `ssh worker1 'sudo swapoff -a'`
2. Persist it by removing the swap line from /etc/fstab (not modelled here).
3. `ssh worker1 'free -m'` should show Swap: 0.
</details>

<details><summary>Task 3 hints</summary>

1. `ssh worker1 'sudo systemctl restart kubelet'`
2. `kubectl get nodes`
3. Restart only works after the cause is fixed.
</details>

<details><summary>Solution</summary>

```bash
ssh worker1 'journalctl -u kubelet'
ssh worker1 'sudo swapoff -a'
ssh worker1 'sudo systemctl restart kubelet'
kubectl get nodes
```
</details>
