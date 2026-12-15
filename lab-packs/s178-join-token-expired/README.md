# The node will not join: the saved join command is a day old

> **Partly simulator-based.** This lab uses things a plain kind cluster cannot reproduce (node shell access, control-plane faults, or host files). Setup creates what it can; checks marked `simulator-only` always pass here, so rely on the task text and your own `kubectl` verification. Host files are written under `$HOME/`.

**Track:** CKA · **Level:** Intermediate · **Time:** 12 min · **Namespace:** `join-lab`

`worker2` was rebuilt and is waiting to rejoin. The saved command in `/root/join.txt` fails with an invalid-or-expired token error. The node has already been removed from the cluster and reset. Join it with a valid command and confirm `web` runs 3 Ready replicas again.

## Tasks

1. **Get a join command that is valid today** — 
2. **Join `worker2` and get `web` back to 3 Ready replicas** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. Try the saved command on `worker2` and read the error.
2. Tokens are created on the control plane: `ssh cp1 'sudo kubeadm token create --print-join-command'`.
</details>

<details><summary>Task 2 hints</summary>

1. Run the printed command on `worker2` with sudo.
2. `kubectl get nodes`
</details>

<details><summary>Solution</summary>

```bash
cat /root/join.txt
ssh cp1 'sudo kubeadm token create --print-join-command'
ssh worker2 'sudo kubeadm join 192.168.49.2:6443 --token d7k2xp.9f4s1d6h3q0w5z2c --discovery-token-ca-cert-hash sha256:7f1c0a5f9e1c3b9d2a4e6f8081726354a9b8c7d6e5f4031221b0a99887766554'
kubectl get nodes
```
</details>
