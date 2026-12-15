# Only the admin certificate expired: renew it and refresh the kubeconfig

> **Partly simulator-based.** This lab uses things a plain kind cluster cannot reproduce (node shell access, control-plane faults, or host files). Setup creates what it can; checks marked `simulator-only` always pass here, so rely on the task text and your own `kubectl` verification. Host files are written under `$HOME/`.

**Track:** CKA · **Level:** Advanced · **Time:** 15 min · **Namespace:** `shop`

Every `kubectl` call from this workstation fails with `You must be logged in to the server (Unauthorized)`. The API server is healthy: the pods keep running. The client certificate in `~/.kube/config` (a copy of `/etc/kubernetes/admin.conf` from `cp1`) expired. Find out which certificate it is, renew only that one on `cp1`, and refresh the workstation kubeconfig. kubectl is unusable until then, so use ssh for the node.

## Tasks

1. **Check expiry on `cp1` and find the expired certificate** — 
2. **Renew only `admin.conf`** — 
3. **Refresh the workstation kubeconfig; kubectl works** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `ssh cp1 'sudo kubeadm certs check-expiration'`
2. Look for `<invalid>` in the residual time column.
</details>

<details><summary>Task 2 hints</summary>

1. `ssh cp1 'sudo kubeadm certs renew admin.conf'`
</details>

<details><summary>Task 3 hints</summary>

1. `scp cp1:/etc/kubernetes/admin.conf ~/.kube/config`
2. Copying before the renewal copies the expired certificate again.
</details>

<details><summary>Solution</summary>

```bash
ssh cp1 'sudo kubeadm certs check-expiration'
ssh cp1 'sudo kubeadm certs renew admin.conf'
scp cp1:/etc/kubernetes/admin.conf ~/.kube/config
kubectl get nodes
```
</details>
