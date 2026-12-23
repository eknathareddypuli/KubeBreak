# Four workers, one is flooding its log: find it and quiet it

**Track:** CKAD, CKA · **Level:** Intermediate · **Time:** 10 min · **Namespace:** `fleet`

Namespace `fleet` runs four single-pod Deployments `w1` to `w4`. Disk alerts say one of them logs an error every second. Find it by reading the logs, write its Deployment name to `/root/noisy.txt`, then lower its log level by setting the environment variable `LOG_LEVEL=warn` on that Deployment only.

## Tasks

1. **`/root/noisy.txt` names the noisy Deployment** — 
2. **Only `w3` has `LOG_LEVEL=warn`** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl logs deploy/w1 -n fleet --tail=3`, then the same for w2 to w4.
2. A `for d in w1 w2 w3 w4; do ...; done` loop does it in one line.
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl set env deployment/w3 LOG_LEVEL=warn -n fleet`
</details>

<details><summary>Solution</summary>

```bash
for d in w1 w2 w3 w4; do kubectl logs deploy/$d -n fleet --tail=1; done
echo w3 > /root/noisy.txt
kubectl set env deployment/w3 LOG_LEVEL=warn -n fleet
```
</details>
