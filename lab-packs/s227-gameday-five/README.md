# Game day: five independent faults in the bazaar

**Track:** CKA, CKAD · **Level:** Expert · **Time:** 35 min · **Namespace:** `bazaar`

Namespace `bazaar` runs five workloads and every one of them is broken in a different way. `frontend` (2 pods) must answer to the `tester` pod; Service `cart` must answer on port 80 for `tester`; `orders` (1 pod), `mailer` (1 pod) and `search` (1 pod) must be Ready. Nothing was changed on purpose. Find each cause from the evidence and fix it. Treat it as a timed drill: 35 minutes.

## Tasks

1. **`tester` reaches `frontend:80`** — 
2. **`tester` reaches `cart:80`** — 
3. **`orders` pod Ready** — 
4. **`mailer` pod Ready** — 
5. **`search` pod Ready** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. The pods are Ready but a policy selects them and allows nothing in.
2. `kubectl get netpol -n bazaar` and `kubectl describe netpol frontend-lockdown -n bazaar`.
3. Add an ingress rule from pods labelled `run=tester`.
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl get endpoints cart -n bazaar` is empty.
2. Compare the Service selector with the pod labels.
</details>

<details><summary>Task 3 hints</summary>

1. The pod is Pending: read the scheduling event.
2. It asks for far more memory than any node has. Request 64Mi.
</details>

<details><summary>Task 4 hints</summary>

1. `CreateContainerConfigError`: a Secret is missing.
2. Create `mailer-secret` with the key `API_KEY`.
</details>

<details><summary>Task 5 hints</summary>

1. `ErrImagePull` / `ImagePullBackOff`: the tag does not exist. Use `nginx:1.25`.
</details>

<details><summary>Solution</summary>

```bash
kubectl get pods -n bazaar
kubectl patch netpol frontend-lockdown -n bazaar --type=merge -p '{"spec":{"ingress":[{"from":[{"podSelector":{"matchLabels":{"run":"tester"}}}]}]}}'
kubectl patch svc cart -n bazaar --type=json -p '[{"op":"replace","path":"/spec/selector/app","value":"cart"}]'
kubectl patch deploy orders -n bazaar --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/resources/requests/memory","value":"64Mi"}]'
kubectl create secret generic mailer-secret -n bazaar --from-literal=API_KEY=demo-key
kubectl set image deploy/search search=nginx:1.25 -n bazaar
kubectl get pods -n bazaar
```
</details>
