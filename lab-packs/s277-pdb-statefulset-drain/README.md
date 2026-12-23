# Drain hangs on a StatefulSet: the budget allows zero disruptions

**Track:** CKA · **Level:** Advanced · **Time:** 12 min · **Namespace:** `data`

StatefulSet `store` in `data` runs 3 replicas and its PodDisruptionBudget `store-pdb` demands `minAvailable: 3`, so no pod can ever be evicted. Cordon and drain `worker1` for maintenance without deleting the PDB: lower `minAvailable` to 2 (a 3-replica quorum can lose one), then drain the node.

## Tasks

1. **The budget allows one disruption (`minAvailable: 2`) and still exists** — 
2. **`worker1` is drained and no `store` pod runs on it** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl patch pdb store-pdb -n data -p ...`
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl drain worker1 --ignore-daemonsets --delete-emptydir-data`
</details>

<details><summary>Solution</summary>

```bash
kubectl patch pdb store-pdb -n data -p '{"spec":{"minAvailable":2}}'
kubectl drain worker1 --ignore-daemonsets --delete-emptydir-data
```
</details>
