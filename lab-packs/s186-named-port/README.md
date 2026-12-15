# Service targetPort by name: no endpoints

**Track:** CKAD, CKA · **Level:** Intermediate · **Time:** 10 min · **Namespace:** `port-lab`

The Service `api` in `port-lab` has no endpoints, though its pods are Running and Ready and the selector matches. The Service sends traffic to `targetPort: http`; the container declares a port with a different name. Fix the Service (not the pods) so `api` has endpoints.

## Tasks

1. **Find the declared port name** — 
2. **`api` has two endpoints** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. Check the Service's endpoints in the namespace: they are empty although the pods are Ready.
2. The container ports of a pod are in its spec: use `-o jsonpath` or `describe` on one pod.
</details>

<details><summary>Task 2 hints</summary>

1. Endpoints are filled in as soon as the name resolves.
</details>

<details><summary>Solution</summary>

```bash
kubectl get ep api -n port-lab
kubectl get pods -n port-lab -o jsonpath='{.items[0].spec.containers[0].ports}'
kubectl patch svc api -n port-lab -p '{"spec":{"ports":[{"port":80,"targetPort":"web"}]}}'
kubectl get ep api -n port-lab -o wide
```
</details>
