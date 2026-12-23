# The agent pod comes back every time you delete it

**Track:** CKA · **Level:** Intermediate · **Time:** 10 min · **Namespace:** `agents`

DaemonSet `agent` in `agents` runs on every worker. `worker2` is being used for a license-bound job and must not run the agent. Deleting the pod on `worker2` does not help: the DaemonSet recreates it. Change the DaemonSet so it does not schedule on `worker2` (use a node affinity or a selector on a label you add to the other nodes). Do not delete the DaemonSet.

## Tasks

1. **No `agent` pod runs on `worker2`, and the DaemonSet still exists and runs elsewhere** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl label node worker1 agent=yes`, then add a `nodeSelector` of `agent: yes` to the DaemonSet template.
2. Or use `nodeAffinity` with `NotIn` on `kubernetes.io/hostname`.
</details>

<details><summary>Solution</summary>

```bash
kubectl label node worker1 agent=yes
kubectl patch ds agent -n agents -p '{"spec":{"template":{"spec":{"nodeSelector":{"agent":"yes"}}}}}'
```
</details>
