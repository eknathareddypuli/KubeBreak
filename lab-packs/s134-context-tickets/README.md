# Three tickets, three contexts: switch first, then act

**Track:** CKA, CKAD · **Level:** Intermediate · **Time:** 12 min · **Namespace:** `default`

Exam style: each ticket says which context to use. **A** (context `eu`): scale `web` to 4. **B** (context `us`): delete the stuck pod `migrate`. **C** (context `stg`): create ConfigMap `flags` with `FEATURE=on`. Your shell starts on `stg`. Do not use `-n`: the contexts carry the namespace. (In the simulator the three "clusters" are three namespaces.)

## Tasks

1. **Ticket A: context `eu`, scale `web` to 4** — 
2. **Ticket B: context `us`, delete the stuck pod `migrate`** — 
3. **Ticket C: context `stg`, create ConfigMap `flags` (FEATURE=on)** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl config use-context eu`
2. `kubectl scale deploy web --replicas=4`
3. `kubectl config current-context` before you act.
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl config use-context us`
2. `kubectl delete pod migrate`
3. It is a bare pod: nothing recreates it.
</details>

<details><summary>Task 3 hints</summary>

1. `kubectl config use-context stg`
2. `kubectl create configmap flags --from-literal=FEATURE=on`
3. Leave your shell on `stg`, the safest context.
</details>

<details><summary>Solution</summary>

```bash
kubectl config use-context eu
kubectl scale deploy web --replicas=4
kubectl config use-context us
kubectl delete pod migrate
kubectl config use-context stg
kubectl create configmap flags --from-literal=FEATURE=on
kubectl config current-context
```
</details>
