# Adapter pattern: expose legacy logs to a collector

**Track:** CKAD · **Level:** Intermediate · **Time:** 15 min · **Namespace:** `adapter-lab`

The Deployment `legacy-app` in `adapter-lab` writes its log to `/var/log/app` inside an `emptyDir` volume named `logs`. A collector expects JSON on the container's stdout. Add an **adapter** sidecar named `exporter` (image `busybox:1.36`) to the pod template: it mounts the same `logs` volume at `/logs` **read-only** and keeps running (use `tail -f`). Do not change the app container.

## Tasks

1. **Add the `exporter` container sharing `logs` read-only** — 
2. **The adapter keeps running and the pod is Ready with both containers** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl edit deploy legacy-app -n adapter-lab`
2. The new container needs `volumeMounts: [{name: logs, mountPath: /logs, readOnly: true}]` and a command such as `["sh","-c","tail -f /logs/app.log"]`.
</details>

<details><summary>Task 2 hints</summary>

1. A container whose command finishes exits and restarts: use `tail -f`.
2. `kubectl get pods -n adapter-lab` shows `2/2`.
</details>

<details><summary>Solution</summary>

```bash
kubectl patch deploy legacy-app -n adapter-lab --type=json -p '[{"op":"add","path":"/spec/template/spec/containers/-","value":{"name":"exporter","image":"busybox:1.36","command":["sh","-c","tail -f /logs/app.log"],"volumeMounts":[{"name":"logs","mountPath":"/logs","readOnly":true}]}}]'
kubectl rollout status deploy/legacy-app -n adapter-lab
```
</details>
