# Incident: work stopped landing after maintenance

**Track:** CKA · **Level:** Expert · **Time:** 22 min · **Namespace:** `jobs`

After maintenance, `batch` in `jobs` (3 replicas) has Pending pods. It needs a node labelled `pool=batch`, and the only node meant for it, `worker2`, was left **cordoned** and **tainted** `maintenance=true:NoSchedule`, and nobody added the label. Make `batch` run 3 Ready pods on `worker2` without removing the nodeSelector and without touching `worker1`.

## Tasks

1. **`worker2` carries the label `pool=batch`** — 
2. **`worker2` is schedulable again** — 
3. **`batch` tolerates the maintenance taint (the taint stays)** — 
4. **`batch` has 3 Ready pods and all of them are on `worker2`** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl describe pod` says no node matches the selector. `kubectl get nodes --show-labels`
2. `kubectl label node worker2 pool=batch`
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl get nodes` shows SchedulingDisabled.
2. `kubectl uncordon worker2`
</details>

<details><summary>Task 3 hints</summary>

1. `kubectl describe node worker2 | grep -i taint`
2. Add a toleration for `maintenance=true:NoSchedule` to the Deployment pod template. Do not remove the taint.
</details>

<details><summary>Task 4 hints</summary>

1. `kubectl get pods -n jobs -o wide`
</details>

<details><summary>Solution</summary>

```bash
kubectl get nodes --show-labels
kubectl label node worker2 pool=batch
kubectl uncordon worker2
kubectl describe node worker2
kubectl patch deploy batch -n jobs --type=json -p '[{"op":"add","path":"/spec/template/spec/tolerations","value":[{"key":"maintenance","operator":"Equal","value":"true","effect":"NoSchedule"}]}]'
kubectl get pods -n jobs -o wide
```
</details>
