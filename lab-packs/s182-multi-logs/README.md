# Two containers in one pod: which one is crashing?

**Track:** CKAD, CKA · **Level:** Intermediate · **Time:** 12 min · **Namespace:** `logs-lab`

The `checkout` Deployment in `logs-lab` runs two containers per pod: `web` and `sync`. Pods show `1/2` and restart. `kubectl logs <pod>` without a container name asks you to pick one. Save the log of the **previous** (crashed) run of the failing container to `/root/sync-crash.log`, read what it says, and fix the Deployment so both containers stay up.

## Tasks

1. **Save the previous run of the crashing container to `/root/sync-crash.log`** — 
2. **Fix the port typo in the Deployment so both containers stay up** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl get pods -n logs-lab`: `1/2` shows that one container is failing.
2. `kubectl get pod <pod> -n logs-lab -o jsonpath="{.status.containerStatuses[*].name}"` lists the containers.
3. `kubectl logs <pod> -n logs-lab -c sync --previous > /root/sync-crash.log`
</details>

<details><summary>Task 2 hints</summary>

1. The log shows the port it tried: `6397`. A cache normally listens on `6379`.
2. Edit the Deployment: `kubectl edit deploy checkout -n logs-lab`, or export, `sed` and `replace`.
</details>

<details><summary>Solution</summary>

```bash
kubectl get pods -n logs-lab
kubectl logs $(kubectl get pods -n logs-lab -o jsonpath='{.items[0].metadata.name}') -n logs-lab -c sync --previous > /root/sync-crash.log
kubectl get deploy checkout -n logs-lab -o yaml | sed 's/6397/6379/g; s/exit 1/sleep 3600/; s/ERROR connection refused (cache:6379)/connected/' | kubectl replace -f -
kubectl rollout status deploy/checkout -n logs-lab
```
</details>
