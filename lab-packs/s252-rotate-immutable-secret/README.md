# Rotate an immutable Secret by name (v1 → v2)

**Track:** CKAD, CKA · **Level:** Advanced · **Time:** 10 min · **Namespace:** `vault`

Secret `db-v1` is **immutable** and holds the old database password. Deployment `api` in `vault` reads it through `secretKeyRef`. Rotate to the new password `n3w-pass`: create `db-v2` (also immutable) with key `password`, point the Deployment at it, and keep the pods Ready. `db-v1` stays until the rollout is proven.

## Tasks

1. **`db-v2` exists, is immutable, and has the new password** — 
2. **The Deployment reads `db-v2` and is Ready; `db-v1` still exists** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl create secret generic db-v2 --from-literal=password=n3w-pass -n vault`
2. Set `immutable: true` with `kubectl patch secret db-v2 -n vault -p '{"immutable":true}'`
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl set env` cannot switch a secretKeyRef name; patch the env entry.
2. `kubectl rollout status deployment/api -n vault`
</details>

<details><summary>Solution</summary>

```bash
kubectl create secret generic db-v2 --from-literal=password=n3w-pass -n vault
kubectl patch secret db-v2 -n vault -p '{"immutable":true}'
kubectl patch deploy api -n vault --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/env/0/valueFrom/secretKeyRef/name","value":"db-v2"}]'
kubectl rollout status deployment/api -n vault
```
</details>
