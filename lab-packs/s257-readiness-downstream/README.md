# Every pod NotReady at once: the probe checks a dependency

**Track:** CKAD, CKA · **Level:** Advanced · **Time:** 12 min · **Namespace:** `gate`

Deployment `gateway` in `gate` has three replicas and all of them are NotReady, and some restart. Both probes call `/db-health`, which asks the database. The database is slow today, so the whole fleet leaves the Service. Make both probes check only the process itself (path `/`) so the pods stay up and the Service keeps its endpoints.

## Tasks

1. **Readiness probes `/`** — 
2. **Liveness probes `/`** — 
3. **All three pods are Ready** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl describe pod -n gate`: "Readiness probe failed ... 404".
</details>

<details><summary>Task 2 hints</summary>

1. Liveness failures restart the container: it is the more dangerous of the two.
</details>

<details><summary>Task 3 hints</summary>

1. `kubectl rollout status deployment/gateway -n gate`
</details>

<details><summary>Solution</summary>

```bash
kubectl patch deploy gateway -n gate --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/readinessProbe/httpGet/path","value":"/"},{"op":"replace","path":"/spec/template/spec/containers/0/livenessProbe/httpGet/path","value":"/"}]'
kubectl rollout status deployment/gateway -n gate
```
</details>
