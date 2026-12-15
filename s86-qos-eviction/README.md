# Memory pressure: who gets evicted first?

> **Partly simulator-based.** This lab uses things a plain kind cluster cannot reproduce (node shell access, control-plane faults, or host files). Setup creates what it can; checks marked `simulator-only` always pass here, so rely on the task text and your own `kubectl` verification. Host files are written under `$HOME/`.

**Track:** CKA · **Level:** Advanced · **Time:** 12 min · **Namespace:** `shop`

`worker1` reports **MemoryPressure** because `batchjob` pods run with no memory limit. The kubelet evicts pods by QoS class — your important `api` has no requests/limits, so it is evicted first. Stop the hog, then make `api` Guaranteed.

## Tasks

1. **Cap the memory hog** — 
2. **Make api Guaranteed (requests = limits)** — 
3. **Both workloads healthy again** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl describe node worker1` shows MemoryPressure.
2. `kubectl set resources deploy/batchjob -n shop --limits=cpu=200m,memory=256Mi --requests=cpu=100m,memory=128Mi`
</details>

<details><summary>Task 2 hints</summary>

1. Guaranteed pods are evicted last.
2. `kubectl set resources deploy/api -n shop --limits=cpu=200m,memory=128Mi --requests=cpu=200m,memory=128Mi`
</details>

<details><summary>Task 3 hints</summary>


</details>

<details><summary>Solution</summary>

```bash
kubectl describe node worker1
kubectl set resources deploy/batchjob -n shop --limits=cpu=200m,memory=256Mi --requests=cpu=100m,memory=128Mi
kubectl set resources deploy/api -n shop --limits=cpu=200m,memory=128Mi --requests=cpu=200m,memory=128Mi
kubectl get pods -n shop -o wide
```
</details>
