# kubectl apply is refused: requests above limits

**Track:** CKAD · **Level:** Beginner · **Time:** 8 min · **Namespace:** `req-lab`

The manifest `/root/shop/deploy.yaml` defines Deployment `shop` (2 replicas) in `req-lab`. `kubectl apply -f` is refused with an error about the resource requests. Fix the file so it applies, and keep **both** requests and limits for CPU and memory in it (the namespace policy requires them).

## Tasks

1. **Read the validation error** — 
2. **`shop` is created with both requests and limits** — 
3. **Both replicas are Ready** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. Run `kubectl apply -f /root/shop/deploy.yaml` and read the field path in the message.
</details>

<details><summary>Task 2 hints</summary>

1. Lower the CPU request or raise the CPU limit so that the request is not larger than the limit, then apply the file.
</details>

<details><summary>Task 3 hints</summary>

1. `kubectl get pods -n req-lab`
</details>

<details><summary>Solution</summary>

```bash
sed -i 's/cpu: 250m/cpu: 750m/' /root/shop/deploy.yaml
kubectl apply -f /root/shop/deploy.yaml
kubectl rollout status deploy/shop -n req-lab
```
</details>
