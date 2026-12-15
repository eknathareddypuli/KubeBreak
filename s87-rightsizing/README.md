# Right-size requests from VPA-style recommendations

**Track:** CKA, CKAD · **Level:** Intermediate · **Time:** 10 min · **Namespace:** `cost`

Deployment `api` in `cost` requests **2 CPU and 4 Gi** per pod but real usage is tiny, so pods barely fit and the bill is huge. A Vertical Pod Autoscaler recommender (recommendation recorded in ConfigMap `vpa-recommendation`) says: target **cpu 85m / memory 140Mi**, upper bound **cpu 200m / memory 300Mi**. Set requests between the target and the upper bound, and avoid a CPU limit.

## Tasks

1. **Read the recommendation** — 
2. **CPU request between 85m and 200m** — 
3. **Memory request between 140Mi and 300Mi, limit ≥ request** — 
4. **No CPU limit, pods Ready** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl get cm vpa-recommendation -n cost -o yaml`
2. `kubectl top pods -n cost`
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl set resources deploy/api -n cost --requests=cpu=100m,memory=192Mi`
</details>

<details><summary>Task 3 hints</summary>

1. Memory limit protects neighbours: set it to about 2× the request.
2. `kubectl set resources deploy/api -n cost --limits=memory=384Mi`
</details>

<details><summary>Task 4 hints</summary>

1. CPU limits cause throttling even when the node is idle.
2. Remove it: JSON patch `remove` on `.../resources/limits/cpu`.
</details>

<details><summary>Solution</summary>

```bash
kubectl get cm vpa-recommendation -n cost -o yaml
kubectl set resources deploy/api -n cost --requests=cpu=100m,memory=192Mi --limits=memory=384Mi
kubectl patch deploy api -n cost --type=json -p '[{"op":"remove","path":"/spec/template/spec/containers/0/resources/limits/cpu"}]'
kubectl get pods -n cost
```
</details>
