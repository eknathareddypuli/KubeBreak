# AppArmor profile named in the pod but not loaded on the node

> **Partly simulator-based.** This lab uses things a plain kind cluster cannot reproduce (node shell access, control-plane faults, or host files). Setup creates what it can; checks marked `simulator-only` always pass here, so rely on the task text and your own `kubectl` verification. Host files are written under `$HOME/`.

**Track:** CKS · **Level:** Advanced · **Time:** 12 min · **Namespace:** `aa-lab`

The pod `writer` in `aa-lab` uses `appArmorProfile` type `Localhost` with the profile `k8s-deny-write`, and it never starts. The profile text is in `/etc/apparmor.d/k8s-deny-write`. Load it into the kernel on the node, confirm it is listed, and get the pod Running with the profile still attached.

## Tasks

1. **Load `k8s-deny-write` on the node** — 
2. **`writer` is Running** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `aa-status` lists the loaded profiles.
2. `apparmor_parser -r /etc/apparmor.d/k8s-deny-write`
</details>

<details><summary>Task 2 hints</summary>

1. After the profile is loaded the kubelet starts the container.
</details>

<details><summary>Solution</summary>

```bash
aa-status
apparmor_parser -r /etc/apparmor.d/k8s-deny-write
aa-status
kubectl get pod writer -n aa-lab
```
</details>
