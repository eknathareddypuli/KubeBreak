# A noisy namespace: fix the one real fault, leave the rest alone

**Track:** CKA, CKAD · **Level:** Advanced · **Time:** 20 min · **Namespace:** `depot`

Users report that `checkout` in namespace `depot` cannot be reached by the `tester` pod on port 80. Namespace `depot` also holds things that look wrong but are fine: a suspended CronJob `audit-export` (paused on purpose for the quarter), a finished Job `migrate-v2`, and a Deployment `gpu-batch` that stays Pending because no node has a GPU yet, which is expected. Restore `checkout` and change nothing else.

## Tasks

1. **`tester` reaches `checkout:80`** — 
2. **The decoys are untouched** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl get events -n depot` is full of noise. Start from the symptom instead: `kubectl get endpoints checkout -n depot`.
2. The pods are fine; the Service sends traffic to a port nothing listens on. nginx listens on 80.
</details>

<details><summary>Task 2 hints</summary>

1. Do not unsuspend the CronJob, do not delete the Job, do not give `gpu-batch` a different selector.
</details>

<details><summary>Solution</summary>

```bash
kubectl get endpoints checkout -n depot
kubectl patch svc checkout -n depot --type=json -p '[{"op":"replace","path":"/spec/ports/0/targetPort","value":80}]'
kubectl get endpoints checkout -n depot
```
</details>
