# Observability: read the sidecar, keep the evidence, then fix the probes

**Track:** CKAD · **Level:** Advanced · **Time:** 18 min · **Namespace:** `obs`

Deployment `orders` in `obs` has two containers per pod, `app` (nginx) and `audit` (a sidecar that logs what it sees). Pods show `1/2` and never become Ready. First save the `audit` container's log to `/root/audit.log` and the namespace's Warning events to `/root/warn.txt` (evidence comes before the fix). Then repair the readiness probe of `app`, and add a liveness probe on the same path that checks every 10 seconds and tolerates 3 failures.

## Tasks

1. **`/root/audit.log` holds the `audit` container's log** — 
2. **`/root/warn.txt` holds the Warning events of `obs`** — 
3. **The readiness probe checks a path that answers** — 
4. **A liveness probe on `/`, every 10 seconds, 3 failures tolerated** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl get pods -n obs` shows 1/2. With two containers you must name one: `kubectl logs <pod> -n obs -c audit`.
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl get events -n obs --field-selector type=Warning > /root/warn.txt`
2. Do this before the fix; the events stop once the pods are Ready.
</details>

<details><summary>Task 3 hints</summary>

1. The log says `/` answers 200 and `/ready` answers 404.
2. Change `readinessProbe.httpGet.path` to `/`.
</details>

<details><summary>Task 4 hints</summary>

1. `kubectl explain pod.spec.containers.livenessProbe`
2. httpGet path `/` port 80, periodSeconds 10, failureThreshold 3. Keep the readiness probe.
</details>

<details><summary>Solution</summary>

```bash
kubectl get pods -n obs
kubectl logs $(kubectl get pods -n obs -o jsonpath='{.items[0].metadata.name}') -n obs -c audit > /root/audit.log
kubectl get events -n obs --field-selector type=Warning > /root/warn.txt
kubectl patch deploy orders -n obs --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/readinessProbe/httpGet/path","value":"/"},{"op":"add","path":"/spec/template/spec/containers/0/livenessProbe","value":{"httpGet":{"path":"/","port":80},"periodSeconds":10,"failureThreshold":3}}]'
kubectl rollout status deploy/orders -n obs
```
</details>
