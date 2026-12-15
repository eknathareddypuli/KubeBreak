# Upgrade the cluster when a PodDisruptionBudget blocks the first drain

> **Partly simulator-based.** This lab uses things a plain kind cluster cannot reproduce (node shell access, control-plane faults, or host files). Setup creates what it can; checks marked `simulator-only` always pass here, so rely on the task text and your own `kubectl` verification. Host files are written under `$HOME/`.

**Track:** CKA · **Level:** Expert · **Time:** 25 min · **Namespace:** `shop`

The cluster runs **v1.33.0** and must reach **v1.34.0**, control plane first, then `worker1`, then `worker2`, one at a time. `web` runs three replicas and its PodDisruptionBudget `web-pdb` says `minAvailable: 3`, so no pod may ever be evicted. The first `kubectl drain` will refuse. Keep the budget (do not delete it); change it to what a rolling upgrade can live with, and finish with `web` fully Ready.

## Tasks

1. **The control plane is at v1.34.0** — 
2. **`web-pdb` allows one disruption but still exists** — 
3. **`worker1` is at v1.34.0 and schedulable** — 
4. **`worker2` is at v1.34.0, schedulable, and `web` is fully Ready** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `ssh cp1 'sudo kubeadm upgrade plan'`, then install `kubeadm=1.34.0-1.1` before `kubeadm upgrade apply v1.34.0 -y`.
2. Install kubelet and kubectl at 1.34.0 and restart the kubelet on cp1.
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl drain worker1 --ignore-daemonsets --delete-emptydir-data` refuses: read why. `kubectl get pdb -n shop` shows ALLOWED DISRUPTIONS 0.
2. With three replicas, `minAvailable: 2` allows one eviction at a time.
</details>

<details><summary>Task 3 hints</summary>

1. Drain, install kubeadm, `kubeadm upgrade node`, install kubelet, restart it, then `kubectl uncordon worker1`.
</details>

<details><summary>Task 4 hints</summary>

1. Same steps for worker2, only after worker1 is back.
</details>

<details><summary>Solution</summary>

```bash
ssh cp1 'sudo kubeadm upgrade plan'
ssh cp1 'sudo apt-get install -y kubeadm=1.34.0-1.1'
ssh cp1 'sudo kubeadm upgrade apply v1.34.0 -y'
ssh cp1 'sudo apt-get install -y kubelet=1.34.0-1.1 kubectl=1.34.0-1.1'
ssh cp1 'sudo systemctl restart kubelet'
kubectl get pdb -n shop
kubectl patch pdb web-pdb -n shop -p '{"spec":{"minAvailable":2}}'
kubectl drain worker1 --ignore-daemonsets --delete-emptydir-data
ssh worker1 'sudo apt-get install -y kubeadm=1.34.0-1.1'
ssh worker1 'sudo kubeadm upgrade node'
ssh worker1 'sudo apt-get install -y kubelet=1.34.0-1.1'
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
