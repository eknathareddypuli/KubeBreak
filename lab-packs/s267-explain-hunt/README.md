# `kubectl explain` treasure hunt

**Track:** CKAD, CKA · **Level:** Beginner · **Time:** 8 min · **Namespace:** `default`

Use only `kubectl explain` (no web) to answer three questions, one per file. `/root/a1.txt`: the Pod field that sets the DNS policy (field name only). `/root/a2.txt`: the default number of old ReplicaSets a Deployment keeps (a number). `/root/a3.txt`: the container field that holds arguments for the entrypoint (field name only).

## Tasks

1. **`a1.txt` names the DNS policy field** — 
2. **`a2.txt` has the default history limit** — 
3. **`a3.txt` names the arguments field** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl explain pod.spec | grep -i dns`
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl explain deployment.spec.revisionHistoryLimit`
</details>

<details><summary>Task 3 hints</summary>

1. `kubectl explain pod.spec.containers | grep -i arg`
</details>

<details><summary>Solution</summary>

```bash
kubectl explain pod.spec | grep -i dns
echo dnsPolicy > /root/a1.txt
kubectl explain deployment.spec.revisionHistoryLimit
echo 10 > /root/a2.txt
echo args > /root/a3.txt
```
</details>
