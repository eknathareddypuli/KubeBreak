# Upgrade the cluster one minor version (kubeadm)

> **Partly simulator-based.** This lab uses things a plain kind cluster cannot reproduce (node shell access, control-plane faults, or host files). Setup creates what it can; checks marked `simulator-only` always pass here, so rely on the task text and your own `kubectl` verification. Host files are written under `$HOME/`.

**Track:** CKA · **Level:** Advanced · **Time:** 18 min · **Namespace:** `shop`

The cluster runs **v1.33.0** and must move to **v1.34.0** with no downtime for `web`. Order matters: control plane first, then each worker (drain → upgrade → restart kubelet → uncordon). Skipping a minor version is not allowed.

## Tasks

1. **Plan the control-plane upgrade** — Read the plan; this check only confirms the cluster is intact.
2. **Upgrade the control plane to v1.34.0** — 
3. **Upgrade worker1 (drain first)** — 
4. **Upgrade worker2 and keep web running** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `ssh cp1 'sudo kubeadm upgrade plan'`
2. It names the next version and tells you to upgrade kubeadm first.
</details>

<details><summary>Task 2 hints</summary>

1. `ssh cp1 'sudo apt-get install -y kubeadm=1.34.0-1.1'`
2. `ssh cp1 'sudo kubeadm upgrade apply v1.34.0 -y'`
3. Then kubelet: `apt-get install -y kubelet=1.34.0-1.1 kubectl=1.34.0-1.1` and `systemctl restart kubelet`.
</details>

<details><summary>Task 3 hints</summary>

1. `kubectl drain worker1 --ignore-daemonsets --delete-emptydir-data`
2. On the node: install kubeadm, `kubeadm upgrade node`, install kubelet, restart it.
3. `kubectl uncordon worker1`
</details>

<details><summary>Task 4 hints</summary>

1. Repeat the worker steps for worker2.
2. Do not drain both workers at once.
</details>

<details><summary>Solution</summary>

```bash
ssh cp1 'sudo kubeadm upgrade plan'
ssh cp1 'sudo apt-get install -y kubeadm=1.34.0-1.1'
ssh cp1 'sudo kubeadm upgrade apply v1.34.0 -y'
ssh cp1 'sudo apt-get install -y kubelet=1.34.0-1.1 kubectl=1.34.0-1.1'
ssh cp1 'sudo systemctl restart kubelet'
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
