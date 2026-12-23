# Speed run: five objects, no YAML file

**Track:** CKAD, CKA · **Level:** Beginner · **Time:** 8 min · **Namespace:** `speed`

In namespace `speed` create, using only `kubectl create`, `run`, `expose` and `scale` (no YAML files): Deployment `web` (nginx:1.25, 3 replicas); a ClusterIP Service `web` on port 80; a Job `once` (busybox:1.36, command `echo done`); a CronJob `tick` running `*/10 * * * *` (busybox:1.36, `date`); and ConfigMap `cfg` with `a=1`.

## Tasks

1. **Deployment `web` has 3 Ready replicas and Service `web` exposes port 80** — 
2. **Job `once` and CronJob `tick` exist with the right schedule** — 
3. **ConfigMap `cfg` holds `a=1`** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl create deployment web --image=nginx:1.25 --replicas=3 -n speed`
2. `kubectl expose deployment web --port=80 -n speed`
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl create job once --image=busybox:1.36 -n speed -- echo done`
2. `kubectl create cronjob tick --image=busybox:1.36 --schedule="*/10 * * * *" -n speed -- date`
</details>

<details><summary>Task 3 hints</summary>

1. `kubectl create configmap cfg --from-literal=a=1 -n speed`
</details>

<details><summary>Solution</summary>

```bash
kubectl create deployment web --image=nginx:1.25 --replicas=3 -n speed
kubectl expose deployment web --port=80 -n speed
kubectl create job once --image=busybox:1.36 -n speed -- echo done
kubectl create cronjob tick --image=busybox:1.36 --schedule="*/10 * * * *" -n speed -- date
kubectl create configmap cfg --from-literal=a=1 -n speed
```
</details>
