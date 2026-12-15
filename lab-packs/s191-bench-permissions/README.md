# kube-bench FAILs: fix file permissions and ownership

> **Partly simulator-based.** This lab uses things a plain kind cluster cannot reproduce (node shell access, control-plane faults, or host files). Setup creates what it can; checks marked `simulator-only` always pass here, so rely on the task text and your own `kubectl` verification. Host files are written under `$HOME/`.

**Track:** CKS · **Level:** Intermediate · **Time:** 12 min · **Namespace:** `default`

The report `/root/kube-bench.txt` lists four FAILs on the control-plane node, all about files: the API server manifest and the kubelet `kubelet.conf` and service file are too open, and the etcd data directory is not owned by `etcd:etcd`. Fix them with the smallest change that satisfies each check (600 or more restrictive; owner `etcd:etcd`), without changing the content of any file.

## Tasks

1. **The API server manifest is 600 or stricter (check 1.1.2)** — 
2. **The two kubelet files are 600 or stricter (checks 4.1.1 and 4.1.5)** — 
3. **The etcd data directory is owned by `etcd:etcd` (check 1.1.12)** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `stat -c '%a %U:%G' /etc/kubernetes/manifests/kube-apiserver.yaml`
2. `chmod 600 <file>`
</details>

<details><summary>Task 2 hints</summary>

1. The service file is a systemd drop-in under `/etc/systemd/system/kubelet.service.d/`.
</details>

<details><summary>Task 3 hints</summary>

1. `chown -R etcd:etcd /var/lib/etcd`
2. Check with `ls -ld /var/lib/etcd`.
</details>

<details><summary>Solution</summary>

```bash
cat /root/kube-bench.txt
stat -c '%a %U:%G' /etc/kubernetes/manifests/kube-apiserver.yaml /etc/kubernetes/kubelet.conf
chmod 600 /etc/kubernetes/manifests/kube-apiserver.yaml
chmod 600 /etc/kubernetes/kubelet.conf /etc/systemd/system/kubelet.service.d/10-kubeadm.conf
chown -R etcd:etcd /var/lib/etcd
ls -ld /var/lib/etcd
```
</details>
