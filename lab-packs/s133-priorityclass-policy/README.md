# PriorityClass: a missing class and a batch job that evicts

**Track:** CKA · **Level:** Advanced · **Time:** 15 min · **Namespace:** `shop-p`

Two problems in `shop-p`. First, `checkout` references PriorityClass `business-critical`, which does not exist, so its pods cannot even be created. Second, the batch Deployment `nightly-report` uses class `report-prio` (value 50000) and keeps **evicting** other pods whenever it runs. Create the missing class (value 1000000), then make `report-prio` stop preempting while keeping its value.

## Tasks

1. **Create PriorityClass `business-critical` (value 1000000)** — 
2. **`checkout` runs 2 Ready pods and the fillers are only partly displaced** — 
3. **`report-prio` keeps value 50000 but never preempts (`preemptionPolicy: Never`)** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl describe rs -n shop-p` → `no PriorityClass with name business-critical was found`.
2. PriorityClass is cluster-scoped: `apiVersion: scheduling.k8s.io/v1`, field `value` at the top level.
3. No `globalDefault: true` (only one class may be the default).
</details>

<details><summary>Task 2 hints</summary>

1. The new class outranks `low`, so the scheduler preempts filler pods.
2. `kubectl get pods -n shop-p -o wide`
3. Fillers are recreated by their Deployment and wait Pending.
</details>

<details><summary>Task 3 hints</summary>

1. Try `kubectl patch pc report-prio --type=merge -p '{"preemptionPolicy":"Never"}'`: Forbidden, the field is immutable.
2. Delete the class and create it again with `preemptionPolicy: Never` and the same value.
3. Deployments that name the class keep working: they reference it by name.
</details>

<details><summary>Solution</summary>

```bash
kubectl apply -f - <<'EOF'
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata:
  name: business-critical
value: 1000000
EOF
kubectl get pods -n shop-p -o wide
kubectl delete pc report-prio
kubectl apply -f - <<'EOF'
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata:
  name: report-prio
value: 50000
preemptionPolicy: Never
EOF
```
</details>
