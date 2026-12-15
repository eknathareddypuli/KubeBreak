# A password was committed in a ConfigMap

**Track:** CKS, CKAD · **Level:** Intermediate · **Time:** 15 min · **Namespace:** `secret-lab`

The ConfigMap `app-config` in `secret-lab` holds `DB_PASSWORD=hunter2` next to harmless settings, and the Deployment `api` reads it with `envFrom`. A ConfigMap is not secret storage (it is readable by anyone who can read the namespace and is often committed to git). Move the password to a Secret named `db-credentials`, **rotate it to a new value** (the old one has leaked), remove it from the ConfigMap, and make `api` read it from the Secret. The other settings must keep working.

## Tasks

1. **The password is gone from the ConfigMap** — 
2. **A Secret `db-credentials` holds a NEW password** — 
3. **`api` reads the password from the Secret and is Ready** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. Replace the ConfigMap data without the key: `kubectl get cm app-config -o yaml`, edit, `replace`.
2. Or `kubectl patch cm app-config --type=json -p '[{"op":"remove","path":"/data/DB_PASSWORD"}]'`.
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl create secret generic db-credentials -n secret-lab --from-literal=DB_PASSWORD=<new value>`
2. The new value must differ from `hunter2`.
</details>

<details><summary>Task 3 hints</summary>

1. Add `env` with `valueFrom.secretKeyRef` (name `db-credentials`, key `DB_PASSWORD`), keep `envFrom` for the ConfigMap.
</details>

<details><summary>Solution</summary>

```bash
kubectl patch cm app-config -n secret-lab --type=json -p '[{"op":"remove","path":"/data/DB_PASSWORD"}]'
kubectl create secret generic db-credentials -n secret-lab --from-literal=DB_PASSWORD=N3w-r0tated-pw
kubectl patch deploy api -n secret-lab --type=json -p '[{"op":"add","path":"/spec/template/spec/containers/0/env","value":[{"name":"DB_PASSWORD","valueFrom":{"secretKeyRef":{"name":"db-credentials","key":"DB_PASSWORD"}}}]}]'
kubectl rollout status deploy/api -n secret-lab
```
</details>
