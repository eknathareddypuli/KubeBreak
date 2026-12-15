# Five warnings in the namespace: find the one that matters

**Track:** CKAD, CKA · **Level:** Intermediate · **Time:** 12 min · **Namespace:** `events-lab`

Customers report that the `shop` Service in `events-lab` has no healthy backends. `kubectl get events` shows warnings from several workloads, most of them old, unrelated problems nobody owns. Filter the events down to the object you were asked about, write the **name of the missing object** that keeps the `shop` pods from starting into `/root/culprit.txt`, and fix `shop` without touching the other workloads.

## Tasks

1. **Record the missing object that blocks the `shop` pods** — 
2. **Make `shop` healthy with two ready pods** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl get pods -n events-lab` shows which pods are not Ready.
2. `kubectl events -n events-lab --for pod/<shop pod>`: the Warning names the object it could not find.
3. `echo <name> > /root/culprit.txt`
</details>

<details><summary>Task 2 hints</summary>

1. Create the missing object in the same namespace. Any key will do for the mount.
2. `kubectl create configmap shop-config -n events-lab --from-literal=app.conf=ok`
</details>

<details><summary>Solution</summary>

```bash
kubectl get pods -n events-lab
kubectl events -n events-lab --types=Warning
kubectl events -n events-lab --for pod/$(kubectl get pods -n events-lab -l app=shop -o jsonpath='{.items[0].metadata.name}')
echo shop-config > /root/culprit.txt
kubectl create configmap shop-config -n events-lab --from-literal=app.conf=ok
kubectl get pods -n events-lab -l app=shop
```
</details>
