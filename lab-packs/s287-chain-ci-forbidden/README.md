# Chain: the CI account is forbidden to deploy

**Track:** CKA, CKS · **Level:** Intermediate · **Time:** 12 min · **Namespace:** `apps`

The ServiceAccount `ci-bot` (in namespace `ci`) must be able to create Deployments in namespace `apps`, and nothing wider. It gets "forbidden". A Role and a RoleBinding exist, but each has a mistake. Use `kubectl auth can-i --as=system:serviceaccount:ci:ci-bot -n apps ...` to test as you go.

## Tasks

1. **`ci-bot` can create deployments in `apps`** — 
2. **The broken binding in `ci` is gone** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. The Role is in `ci`, not `apps`: a Role only works in its own namespace.
2. `kubectl create role deployer -n apps --verb=create,get,list --resource=deployments.apps`
3. The binding in `ci` names `ci-bots` (a typo) and sits in the wrong namespace. Create the binding in `apps` with `kubectl create rolebinding`.
</details>

<details><summary>Task 2 hints</summary>

1. A binding that names a ServiceAccount that does not exist is clutter and a trap for the next person.
2. `kubectl get rolebinding -n ci`, then delete the one that names `ci-bots`.
</details>

<details><summary>Solution</summary>

```bash
kubectl create role deployer -n apps --verb=create,get,list --resource=deployments.apps
kubectl create rolebinding deployer-binding -n apps --role=deployer --serviceaccount=ci:ci-bot
kubectl delete rolebinding deployer-binding -n ci
kubectl auth can-i create deployments --as=system:serviceaccount:ci:ci-bot -n apps
```
</details>
