# Generate YAML, edit it, apply it

**Track:** CKAD, CKA · **Level:** Beginner · **Time:** 8 min · **Namespace:** `gen`

Create namespace-scoped Deployment `report` (nginx:1.25) in `gen` the fast way: generate its YAML with `--dry-run=client -o yaml` into `/home/student/report.yaml`, edit the file so it has 2 replicas and a CPU limit of `200m`, then apply the file.

## Tasks

1. **The file exists and mentions the CPU limit** — 
2. **The Deployment has 2 replicas and the limit** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl create deployment report --image=nginx:1.25 -n gen --dry-run=client -o yaml > /home/student/report.yaml`
2. Use `sed` to add `replicas`, or edit with `vi`; add `resources: {limits: {cpu: 200m}}` under the container.
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl apply -f /home/student/report.yaml`
</details>

<details><summary>Solution</summary>

```bash
kubectl create deployment report --image=nginx:1.25 -n gen --dry-run=client -o yaml > /home/student/report.yaml
sed -i 's/replicas: 1/replicas: 2/' /home/student/report.yaml
sed -i 's/image: nginx:1.25/image: nginx:1.25\n          resources: {limits: {cpu: 200m}}/' /home/student/report.yaml
kubectl apply -f /home/student/report.yaml
```
</details>
