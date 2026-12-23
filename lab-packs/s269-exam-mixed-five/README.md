# Mixed five: small tasks, one clock

**Track:** CKAD, CKA · **Level:** Intermediate · **Time:** 10 min · **Namespace:** `mix`

Five small jobs in namespace `mix`, as in a timed exam. (1) Scale Deployment `front` to 4. (2) Label Deployment `front` with `tier=web`. (3) Change the image of `back` to `nginx:1.26`. (4) Create a ClusterIP Service `back` on port 8080 targeting 80. (5) Create ConfigMap `limits` with `max=10`. Do them in order of speed, not of listing.

## Tasks

1. **`front` runs 4 replicas and has label `tier=web`** — 
2. **`back` uses `nginx:1.26` and Service `back` maps 8080 to 80** — 
3. **ConfigMap `limits` has `max=10`** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl scale deploy front --replicas=4 -n mix`
2. `kubectl label deploy front tier=web -n mix`
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl set image deploy/back back=nginx:1.26 -n mix`
2. `kubectl expose deploy back --port=8080 --target-port=80 -n mix`
</details>

<details><summary>Task 3 hints</summary>

1. `kubectl create cm limits --from-literal=max=10 -n mix`
</details>

<details><summary>Solution</summary>

```bash
kubectl scale deploy front --replicas=4 -n mix
kubectl label deploy front tier=web -n mix
kubectl set image deploy/back back=nginx:1.26 -n mix
kubectl expose deploy back --port=8080 --target-port=80 -n mix
kubectl create cm limits --from-literal=max=10 -n mix
```
</details>
