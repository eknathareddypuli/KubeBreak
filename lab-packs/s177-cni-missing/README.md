# Every new pod is stuck in ContainerCreating

**Track:** CKA · **Level:** Advanced · **Time:** 12 min · **Namespace:** `cni-lab`

After a node rebuild, new pods in `cni-lab` stay `ContainerCreating`. `kubectl describe` shows a sandbox error. The runtime reads `/etc/cni/net.d`; during the rebuild someone parked the one config there under another name. Restore networking for new pods without changing the workload.

## Tasks

1. **Read the pod events and find what is missing** — 
2. **Both `web` pods are Ready** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl describe pod -n cni-lab`: look at the last event.
2. `ls /etc/cni/net.d`: the runtime only loads files ending in `.conf`, `.conflist` or `.json`.
</details>

<details><summary>Task 2 hints</summary>

1. The kubelet retries the sandbox, so pods start by themselves once the config is valid.
</details>

<details><summary>Solution</summary>

```bash
kubectl describe pods -n cni-lab
ls /etc/cni/net.d
mv /etc/cni/net.d/10-bridge.conflist.disabled /etc/cni/net.d/10-bridge.conflist
kubectl get pods -n cni-lab
```
</details>
