# Slow but not crashing: a CPU limit is throttling the API

**Track:** CKA, CKAD · **Level:** Advanced · **Time:** 10 min · **Namespace:** `lat`

Deployment `api` in `lat` has p99 latency spikes while nodes are idle. Its container has a CPU limit of `50m`, so the kernel throttles it every period even though the node has spare CPU. Keep a CPU request of `250m` (what the scheduler needs) but remove the CPU limit entirely. Leave the memory limit as it is.

## Tasks

1. **CPU request is 250m and there is no CPU limit** — 
2. **The memory limit is untouched and pods are Ready** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl set resources deployment/api --requests=cpu=250m -n lat`
2. Remove a limit: `kubectl patch ... --type=json -p '[{"op":"remove","path":"...limits/cpu"}]'`
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl get deploy api -n lat -o yaml`
</details>

<details><summary>Solution</summary>

```bash
kubectl patch deploy api -n lat --type=json -p '[{"op":"remove","path":"/spec/template/spec/containers/0/resources/limits/cpu"},{"op":"replace","path":"/spec/template/spec/containers/0/resources/requests/cpu","value":"250m"}]'
```
</details>
