# Helm release drift: someone scaled it with kubectl

> **Partly simulator-based.** This lab uses things a plain kind cluster cannot reproduce (node shell access, control-plane faults, or host files). Setup creates what it can; checks marked `simulator-only` always pass here, so rely on the task text and your own `kubectl` verification. Host files are written under `$HOME/`.

**Track:** CKA, CKAD · **Level:** Intermediate · **Time:** 12 min · **Namespace:** `store-h`

Release `store` (chart `kd/web`) was installed with 2 replicas, and someone then ran `kubectl scale` to 5 during a sale. The sale is over and the team wants 3 replicas that Helm itself remembers, so the next upgrade does not undo it. Make the release say 3, keep its other settings, and get 3 pods Ready.

## Tasks

1. **Compare what Helm believes with what is running** — 
2. **The release has a new revision that sets 3 replicas** — 
3. **The image tag is still 1.26 and three pods are Ready** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `helm get values store -n store-h` and `kubectl get deploy -n store-h`.
</details>

<details><summary>Task 2 hints</summary>

1. `helm upgrade store kd/web -n store-h --reuse-values --set replicaCount=3`
</details>

<details><summary>Task 3 hints</summary>

1. Without `--reuse-values` the tag would fall back to the chart default.
</details>

<details><summary>Solution</summary>

```bash
helm get values store -n store-h
helm upgrade store kd/web -n store-h --reuse-values --set replicaCount=3
kubectl get pods -n store-h
```
</details>
