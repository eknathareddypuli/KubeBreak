# Topology spread: three pods stay Pending with free nodes

**Track:** CKA · **Level:** Advanced · **Time:** 15 min · **Namespace:** `spread-lab`

Deployment `web` in `spread-lab` (4 replicas, 600m CPU each) must be spread across the two zones, so it carries a `topologySpreadConstraints` entry with `maxSkew: 1` and `whenUnsatisfiable: DoNotSchedule` on `topology.kubernetes.io/zone`. Zone `a` is `worker1`, zone `b` is `worker2`. Only one pod runs; three are Pending even though `worker1` has plenty of CPU. The batch Deployment `hog` (do not touch it) fills most of `worker2`. Get all four `web` pods Running and keep a spread constraint on the pod template.

## Tasks

1. **Find out why the pods are Pending** — 
2. **All four `web` pods Running, spread constraint still present** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl describe pod` on a Pending `web` pod, or `kubectl get events -n spread-lab`.
2. Look for the words `topology spread constraints` and for what else is wrong with the other zone.
</details>

<details><summary>Task 2 hints</summary>

1. The pods cannot go to zone `a` twice in a row (skew 2) and zone `b` has no room. Allow a larger skew or relax `whenUnsatisfiable` to `ScheduleAnyway`.
2. `kubectl edit deploy web -n spread-lab` or `kubectl patch` on the topologySpreadConstraints list.
</details>

<details><summary>Solution</summary>

```bash
kubectl get pods -n spread-lab -o wide
kubectl get events -n spread-lab --field-selector reason=FailedScheduling
kubectl patch deploy web -n spread-lab --type=json -p '[{"op":"replace","path":"/spec/template/spec/topologySpreadConstraints/0/whenUnsatisfiable","value":"ScheduleAnyway"}]'
kubectl rollout status deploy/web -n spread-lab
```
</details>
