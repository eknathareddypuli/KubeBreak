# Chain: users get errors, three things are wrong

**Track:** CKA · **Level:** Intermediate · **Time:** 15 min · **Namespace:** `shop`

Users of `web` in `shop` get errors. The Deployment shows 2 pods "Running", yet nothing answers. There is more than one fault behind this symptom, and fixing one does not make it work. Work from the Service inward: does it select the Pods, does it send traffic to the right port, are the Pods actually Ready? A `tester` pod is available to call the Service from inside.

## Tasks

1. **The Service selects the `web` Pods** — 
2. **The Service sends traffic to the port nginx listens on** — 
3. **Both Pods are Ready** — 
4. **`tester` reaches `web` through the Service** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl get endpoints web -n shop` is empty: nothing is selected.
2. `kubectl get svc web -n shop -o yaml` and compare the selector with `kubectl get pods --show-labels`.
3. Fix `app: web-app` to `app: web`.
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl describe svc web -n shop` shows TargetPort.
2. The container listens on 80.
</details>

<details><summary>Task 3 hints</summary>

1. `kubectl describe pod -n shop -l app=web` shows "Readiness probe failed".
2. The probe asks for `/healthz`, which this image does not serve. Use `/`.
</details>

<details><summary>Task 4 hints</summary>

1. `kubectl exec tester -n shop -- wget -qO- -T 3 web`
</details>

<details><summary>Solution</summary>

```bash
kubectl patch svc web -n shop -p '{"spec":{"selector":{"app":"web"},"ports":[{"port":80,"targetPort":80}]}}'
kubectl patch deploy web -n shop -p '{"spec":{"template":{"spec":{"containers":[{"name":"web","readinessProbe":{"httpGet":{"path":"/","port":80}}}]}}}}'
kubectl exec tester -n shop -- wget -qO- -T 3 web
```
</details>
