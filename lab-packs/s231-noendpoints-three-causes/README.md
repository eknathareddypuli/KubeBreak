# Symptom set: three Services answer nothing, three different causes

**Track:** CKA, CKAD · **Level:** Intermediate · **Time:** 15 min · **Namespace:** `triage-s`

Namespace `triage-s` has three web Deployments, each with its own Service (`shop`, `blog` and `docs`, port 80). From the `tester` pod, none of the three answers. The Services exist and the pods are Running, but each Service is broken in its own way. Make `tester` reach all three.

## Tasks

1. **`tester` reaches `shop:80`** — 
2. **`tester` reaches `blog:80`** — 
3. **`tester` reaches `docs:80`** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl get endpoints shop -n triage-s` is empty. Compare the Service selector with the pod labels.
</details>

<details><summary>Task 2 hints</summary>

1. The Endpoints list has an address but traffic does not arrive: look at the Service `targetPort`.
2. nginx listens on 80, not 8080.
</details>

<details><summary>Task 3 hints</summary>

1. The pod is Running but not Ready, so it is left out of the Endpoints. `kubectl describe pod -l app=docs -n triage-s` shows the readiness probe failing.
2. nginx has no `/ready`. Probe `/`.
</details>

<details><summary>Solution</summary>

```bash
kubectl get endpoints -n triage-s
kubectl patch svc shop -n triage-s --type=json -p '[{"op":"replace","path":"/spec/selector/app","value":"shop"}]'
kubectl patch svc blog -n triage-s --type=json -p '[{"op":"replace","path":"/spec/ports/0/targetPort","value":80}]'
kubectl patch deploy docs -n triage-s --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/readinessProbe/httpGet/path","value":"/"}]'
kubectl get endpoints -n triage-s
```
</details>
