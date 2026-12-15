# A pod with a Localhost seccomp profile will not start

**Track:** CKS · **Level:** Advanced · **Time:** 12 min · **Namespace:** `sec-lab`

The pod `locked` in `sec-lab` asks for the seccomp profile `profiles/block-chmod.json` (type `Localhost`) and stays in `CreateContainerConfigError`. The profile exists in `/root/profiles/block-chmod.json` but was never installed on the node. Install it where the kubelet looks for it and get the pod Running with the profile still enforced.

## Tasks

1. **Install the profile under the kubelet seccomp directory** — 
2. **`locked` is Running** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl describe pod locked -n sec-lab` names the path that cannot be opened.
2. The directory is `/var/lib/kubelet/seccomp/`; keep the `profiles/` sub-path from the pod spec.
</details>

<details><summary>Task 2 hints</summary>

1. The kubelet retries the container start by itself.
</details>

<details><summary>Solution</summary>

```bash
kubectl describe pod locked -n sec-lab
mkdir -p /var/lib/kubelet/seccomp/profiles
cp /root/profiles/block-chmod.json /var/lib/kubelet/seccomp/profiles/block-chmod.json
kubectl get pod locked -n sec-lab
```
</details>
