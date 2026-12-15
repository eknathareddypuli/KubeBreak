# Recover a half-finished upgrade left by the night shift

> **Partly simulator-based.** This lab uses things a plain kind cluster cannot reproduce (node shell access, control-plane faults, or host files). Setup creates what it can; checks marked `simulator-only` always pass here, so rely on the task text and your own `kubectl` verification. Host files are written under `$HOME/`.

**Track:** CKA · **Level:** Expert · **Time:** 25 min · **Namespace:** `shop`

The control plane is already **v1.34.0**. The night shift installed the new packages on `worker1`, restarted its kubelet, and went home: the node is cordoned and NotReady, and `worker2` has not been touched (still v1.33.0). Bring `worker1` back on **v1.34.0**, then upgrade `worker2`, and finish with `web` (3 replicas) fully Ready.

## Tasks

1. **Find why the kubelet on `worker1` does not run, and turn swap off** — 
2. **`worker1` runs kubelet v1.34.0 and is schedulable again** — 
3. **`worker2` is at v1.34.0, schedulable, and `web` is fully Ready** — 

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

1. `ssh worker1 'sudo systemctl restart kubelet'` applies the installed version, now that swap is off.
2. `kubectl uncordon worker1`
</details>

<details><summary>Task 3 hints</summary>

1. Drain worker2 only now. Then kubeadm, `kubeadm upgrade node`, kubelet, restart, uncordon.
</details>

<details><summary>Solution</summary>

```bash
ssh worker1 'journalctl -u kubelet'
ssh worker1 'sudo swapoff -a'
ssh worker1 'sudo systemctl restart kubelet'
kubectl uncordon worker1
kubectl drain worker2 --ignore-daemonsets --delete-emptydir-data
ssh worker2 'sudo apt-get install -y kubeadm=1.34.0-1.1'
ssh worker2 'sudo kubeadm upgrade node'
ssh worker2 'sudo apt-get install -y kubelet=1.34.0-1.1'
ssh worker2 'sudo systemctl restart kubelet'
kubectl uncordon worker2
kubectl get nodes
```
</details>
