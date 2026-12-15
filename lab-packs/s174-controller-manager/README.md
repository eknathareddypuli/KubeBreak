# A Deployment creates no ReplicaSet

**Track:** CKA · **Level:** Advanced · **Time:** 12 min · **Namespace:** `cm-lab`

The Deployment `api` in `cm-lab` exists with 2 desired replicas, but `kubectl get rs` is empty and `READY` stays `0/2`. Existing pods elsewhere still run. Something that turns Deployments into ReplicaSets is not running. Find it and fix it.

## Tasks

1. **Find the component that is down and read why** — 
2. **The controller manager is Running** — 
3. **`api` has a ReplicaSet and 2 Ready pods** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl get pods -n kube-system`: look for a pod that is not Running.
2. `kubectl logs kube-controller-manager-cp1 -n kube-system`
3. The log names a file it cannot open. Compare it with `ls /etc/kubernetes/pki`.
</details>

<details><summary>Task 2 hints</summary>

1. After the manifest is fixed the kubelet restarts the container.
</details>

<details><summary>Task 3 hints</summary>

1. `kubectl get rs,pods -n cm-lab`
</details>

<details><summary>Solution</summary>

```bash
kubectl get rs -n cm-lab
kubectl get pods -n kube-system
kubectl logs kube-controller-manager-cp1 -n kube-system
ls /etc/kubernetes/pki
sed -i 's#ca.keyy#ca.key#' /etc/kubernetes/manifests/kube-controller-manager.yaml
kubectl get rs,pods -n cm-lab
```
</details>
