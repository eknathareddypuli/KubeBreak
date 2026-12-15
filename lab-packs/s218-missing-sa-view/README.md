# Deployment has no pods: its ServiceAccount does not exist

**Track:** CKAD, CKA · **Level:** Intermediate · **Time:** 12 min · **Namespace:** `metrics`

Deployment `reporter` in `metrics` wants two replicas but has no pods. The ReplicaSet events say it cannot look up a service account. Create the account the Deployment names, let it read pods and nothing more in this namespace using the built-in `view` ClusterRole, and get both pods running.

## Tasks

1. **Find the error and the account name** — 
2. **ServiceAccount `metrics-reader` exists** — 
3. **It may read pods in `metrics`, but not delete them or read pods elsewhere** — 
4. **Both pods are running** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl get rs -n metrics` then `kubectl describe rs -n metrics`, or `kubectl get events -n metrics`.
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl create serviceaccount metrics-reader -n metrics`
</details>

<details><summary>Task 3 hints</summary>

1. `kubectl create rolebinding metrics-view -n metrics --clusterrole=view --serviceaccount=metrics:metrics-reader`
2. `kubectl auth can-i list pods -n metrics --as system:serviceaccount:metrics:metrics-reader`
</details>

<details><summary>Task 4 hints</summary>

1. The ReplicaSet retries by itself once the account exists.
</details>

<details><summary>Solution</summary>

```bash
kubectl get events -n metrics
kubectl create serviceaccount metrics-reader -n metrics
kubectl create rolebinding metrics-view -n metrics --clusterrole=view --serviceaccount=metrics:metrics-reader
kubectl get pods -n metrics
```
</details>
