# StatefulSet rollout "complete" but three pods are still on the old image

**Track:** CKA · **Level:** Advanced · **Time:** 12 min · **Namespace:** `queue-lab`

StatefulSet `queue` in `queue-lab` has five pods. A canary release moved the image to `nginx:1.27-alpine` with `partition: 3`, so only `queue-3` and `queue-4` run it. The canary was approved and the release must finish: all five pods on the new image, none left behind, without deleting any pod.

## Tasks

1. **Read the rollout state** — 
2. **Partition lowered to 0** — 
3. **All five pods on `nginx:1.27-alpine` and Ready** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl rollout status sts/queue -n queue-lab` and `kubectl get sts queue -n queue-lab -o jsonpath='{.spec.updateStrategy.rollingUpdate.partition}'`.
</details>

<details><summary>Task 2 hints</summary>

1. The partition is the first ordinal that is updated; `0` means every pod.
2. `kubectl patch sts queue -n queue-lab -p '{"spec":{"updateStrategy":{"rollingUpdate":{"partition":0}}}}'`
</details>

<details><summary>Task 3 hints</summary>

1. The controller replaces pods from the highest ordinal down, one at a time; check `queue-0` to `queue-4`, for example `queue-2`.
2. `kubectl rollout status sts/queue -n queue-lab` waits for it.
</details>

<details><summary>Solution</summary>

```bash
kubectl patch sts queue -n queue-lab -p '{"spec":{"updateStrategy":{"rollingUpdate":{"partition":0}}}}'
kubectl rollout status sts/queue -n queue-lab
kubectl get pods -n queue-lab
```
</details>
