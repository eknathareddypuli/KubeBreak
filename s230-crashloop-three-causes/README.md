# Symptom set: three CrashLoopBackOff pods, three different causes

**Track:** CKA, CKAD · **Level:** Intermediate · **Time:** 15 min · **Namespace:** `triage-c`

In `triage-c`, the Deployments `site`, `crunch` and `batcher` (one pod each) are all in `CrashLoopBackOff`. The restart counter climbs on every one. The container did not fail to start for the same reason: one is killed by a probe, one is killed by the kernel, one exits by itself. Find each reason in `kubectl describe` and get all three Ready.

## Tasks

1. **`site` stops being restarted by its probe** — 
2. **`crunch` is no longer OOMKilled** — 
3. **`batcher` keeps running** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl describe pod -l app=site -n triage-c`: "Liveness probe failed" with a 404.
2. nginx serves `/`, not `/healthz`. Point the probe at `/`.
</details>

<details><summary>Task 2 hints</summary>

1. `Last State: Terminated, Reason: OOMKilled`.
2. The program needs about 150Mi. Raise the memory limit to at least 256Mi.
</details>

<details><summary>Task 3 hints</summary>

1. `kubectl logs -l app=batcher -n triage-c` shows one line, then the container ends with exit code 3.
2. The command exits on purpose. Make it stay in the foreground, for example `sleep 3600`.
</details>

<details><summary>Solution</summary>

```bash
kubectl get pods -n triage-c
kubectl patch deploy site -n triage-c --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/livenessProbe/httpGet/path","value":"/"}]'
kubectl set resources deploy/crunch -n triage-c --limits=memory=256Mi
kubectl patch deploy batcher -n triage-c --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/command","value":["sh","-c","sleep 3600"]}]'
kubectl get pods -n triage-c
```
</details>
