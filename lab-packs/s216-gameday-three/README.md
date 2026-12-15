# Game day: three independent faults in one namespace

**Track:** CKA, CKAD · **Level:** Advanced · **Time:** 25 min · **Namespace:** `gameday`

The `gameday` namespace runs three workloads and each one is broken in a different way: Deployment `web` (2 pods), Deployment `api` (2 pods, with a Service `api` that must answer on port 80 for the `tester` pod), and Deployment `worker` (2 pods). Nothing has been changed on purpose; find each cause from the evidence and fix it. Treat it as a timed drill: 25 minutes.

## Tasks

1. **`web` pods Ready** — 
2. **`tester` reaches `api:80`** — 
3. **`worker` pods Ready** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl describe pod` on a `web` pod: the image reference cannot be found.
2. Use the tag `1.25`.
</details>

<details><summary>Task 2 hints</summary>

1. Pods are Ready, but the Service forwards to the wrong port: compare `targetPort` with the container port.
2. `kubectl exec tester -n gameday -- wget -qO- -T 2 api`
</details>

<details><summary>Task 3 hints</summary>

1. The pod status is `CreateContainerConfigError`: read the event.
2. The ConfigMap key is spelled differently from the one the Deployment asks for.
</details>

<details><summary>Solution</summary>

```bash
kubectl get pods -n gameday
kubectl set image deploy/web web=nginx:1.25 -n gameday
kubectl patch svc api -n gameday --type=json -p '[{"op":"replace","path":"/spec/ports/0/targetPort","value":80}]'
kubectl patch deploy worker -n gameday --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/env/0/valueFrom/configMapKeyRef/key","value":"Mode"}]'
kubectl get pods -n gameday
```
</details>
