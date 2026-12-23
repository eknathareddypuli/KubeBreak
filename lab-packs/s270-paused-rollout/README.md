# The rollout nobody finished: paused, risky, no history

**Track:** CKA, CKAD · **Level:** Advanced · **Time:** 12 min · **Namespace:** `rel2`

Deployment `shop` in `rel2` was paused during a release and never resumed, its strategy allows `maxUnavailable: 100%` (the whole service can go down), and `revisionHistoryLimit: 0` means no rollback is possible. Resume it, set `maxUnavailable` to `25%` with `maxSurge` `25%`, and keep 5 old revisions.

## Tasks

1. **Strategy is 25% unavailable and 25% surge** — 
2. **5 old revisions are kept** — 
3. **The rollout is resumed and all 4 pods are Ready** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl edit deploy shop -n rel2`
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl patch deploy shop -n rel2 -p ...` with `revisionHistoryLimit`.
</details>

<details><summary>Task 3 hints</summary>

1. `kubectl rollout resume deployment/shop -n rel2`
</details>

<details><summary>Solution</summary>

```bash
kubectl patch deploy shop -n rel2 -p '{"spec":{"revisionHistoryLimit":5,"strategy":{"rollingUpdate":{"maxUnavailable":"25%","maxSurge":"25%"}}}}'
kubectl rollout resume deployment/shop -n rel2
```
</details>
