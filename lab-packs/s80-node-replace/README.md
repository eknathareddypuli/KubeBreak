# Replace a dead node (drain, delete, reset, rejoin)

> **Partly simulator-based.** This lab uses things a plain kind cluster cannot reproduce (node shell access, control-plane faults, or host files). Setup creates what it can; checks marked `simulator-only` always pass here, so rely on the task text and your own `kubectl` verification. Host files are written under `$HOME/`.

**Track:** CKA · **Level:** Advanced · **Time:** 15 min · **Namespace:** `shop`

`worker2` has a corrupt disk and is NotReady. Rebuild it: remove it from the cluster cleanly, wipe its kubeadm state, then join it again with a fresh token.

## Tasks

1. **Drain and remove the node object** — 
2. **Reset the node and get a join command** — 
3. **Rejoin worker2; web fully Ready** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl drain worker2 --ignore-daemonsets --delete-emptydir-data --force`
2. `kubectl delete node worker2`
</details>

<details><summary>Task 2 hints</summary>

1. `ssh worker2 'sudo kubeadm reset -f'`
2. `ssh cp1 'sudo kubeadm token create --print-join-command'`
</details>

<details><summary>Task 3 hints</summary>

1. Run the printed join command on worker2 with sudo.
2. `kubectl get nodes`
</details>

<details><summary>Solution</summary>

```bash
kubectl drain worker2 --ignore-daemonsets --delete-emptydir-data --force
kubectl delete node worker2
ssh worker2 'sudo kubeadm reset -f'
ssh cp1 'sudo kubeadm token create --print-join-command'
ssh worker2 'sudo kubeadm join 192.168.49.2:6443 --token abcdef.0123456789abcdef --discovery-token-ca-cert-hash sha256:7f1c0a5f9e1c3b9d2a4e6f8081726354a9b8c7d6e5f4031221b0a99887766554'
kubectl get nodes
```
</details>
