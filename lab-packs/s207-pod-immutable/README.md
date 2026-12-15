# A bare Pod refuses the new CPU limit

**Track:** CKAD · **Level:** Beginner · **Time:** 8 min · **Namespace:** `podimm-lab`

The standalone Pod `batch-runner` in `podimm-lab` has a CPU limit of `100m` and is being throttled. The manifest `/root/runner/pod.yaml` already says `200m`, but `kubectl apply -f` is refused: a Pod's resources cannot be changed in place. Get the Pod running with the `200m` limit, keeping its name.

## Tasks

1. **Read why the apply is refused** — 
2. **`batch-runner` runs with the 200m limit** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl apply -f /root/runner/pod.yaml` and read which fields a Pod update may change.
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl replace --force -f /root/runner/pod.yaml`, or delete the pod and apply the file.
</details>

<details><summary>Solution</summary>

```bash
kubectl replace --force -f /root/runner/pod.yaml
kubectl get pod batch-runner -n podimm-lab
```
</details>
