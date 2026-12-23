# apply fails: the Deployment selector is immutable

**Track:** CKAD, CKA · **Level:** Intermediate · **Time:** 12 min · **Namespace:** `sel-lab`

Deployment `api` in `sel-lab` selects pods by `app: api`. A new manifest `/root/api/deploy.yaml` adds the label `tier: backend` to the selector and the pod template, and `kubectl apply` is refused. The Service `api` (selector `app: api`) must keep serving, and the Deployment must end up selecting on both labels with 2 Ready pods. Apply the new definition.

## Tasks

1. **Read the refusal** — 
2. **`api` selects on `app` and `tier`, with 2 Ready pods** — 
3. **The Service `api` still has endpoints** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl apply -f /root/api/deploy.yaml` and read the field it names.
</details>

<details><summary>Task 2 hints</summary>

1. Delete the Deployment (`--cascade=orphan` keeps the old pods serving), then apply the file.
2. Orphaned old pods stay behind: delete them once the new ones are Ready.
</details>

<details><summary>Task 3 hints</summary>

1. The Service selects `app: api`, which the new pods carry as well.
</details>

<details><summary>Solution</summary>

```bash
kubectl delete deploy api -n sel-lab --cascade=orphan
kubectl apply -f /root/api/deploy.yaml
kubectl rollout status deploy/api -n sel-lab
kubectl get ep api -n sel-lab
```
</details>
