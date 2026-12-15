# Debug a crashing pod with a copy, then fix the real cause

**Track:** CKA, CKAD · **Level:** Advanced · **Time:** 15 min · **Namespace:** `dbgcopy`

Deployment `billing` in `dbgcopy` is in CrashLoopBackOff, which makes it impossible to exec into. Make a debug copy of one of its pods that stays alive (`kubectl debug --copy-to=billing-debug` with a different command), use it to confirm what is wrong, then fix the Deployment and remove the debug pod. The cause is in the Deployment's container command.

## Tasks

1. **A debug copy named `billing-debug` was created** — Kubernetes keeps the pod's events for about an hour after it is deleted, which is what this task looks for.
2. **Deployment `billing` is fixed and Ready** — 
3. **The debug pod is cleaned up** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl get pods -n dbgcopy` to get the crashing pod name.
2. `kubectl debug <pod> -n dbgcopy --copy-to=billing-debug --container=app -- sleep 3600`
3. The copy keeps the same image and environment but replaces the crashing command, so it stays up for you to inspect.
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl logs` of the crashing pod shows the leftover command.
2. `kubectl patch deployment billing -n dbgcopy --type=json -p '[{"op":"remove","path":"/spec/template/spec/containers/0/command"}]'` runs the image's own entrypoint.
</details>

<details><summary>Task 3 hints</summary>

1. `kubectl delete pod billing-debug -n dbgcopy`
</details>

<details><summary>Solution</summary>

```bash
kubectl get pods -n dbgcopy
kubectl debug $(kubectl get pods -n dbgcopy -o name | head -1) -n dbgcopy --copy-to=billing-debug --container=app -- sleep 3600
kubectl patch deployment billing -n dbgcopy --type=json -p '[{"op":"remove","path":"/spec/template/spec/containers/0/command"}]'
kubectl delete pod billing-debug -n dbgcopy
```
</details>
