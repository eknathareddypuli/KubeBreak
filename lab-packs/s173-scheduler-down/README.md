# New pods stay Pending and there are no events at all

**Track:** CKA · **Level:** Advanced · **Time:** 12 min · **Namespace:** `sched-lab`

The `web` Deployment in `sched-lab` was created ten minutes ago. Its pods are `Pending`, but `kubectl describe pod` shows an empty Events section: no `FailedScheduling`, no `Scheduled`. Nodes are fine. Find out which component is not doing its job, and fix it the way you would on a real control plane.

## Tasks

1. **Work out why nothing is scheduling** — 
2. **The scheduler is Running again** — 
3. **Both `web` pods are scheduled and Ready** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl get pods -n kube-system`: is every control-plane pod Running?
2. No events means no scheduler decided anything. Look at the scheduler pod, then its logs: `kubectl logs kube-scheduler-cp1 -n kube-system`.
3. Read `/etc/kubernetes/manifests/kube-scheduler.yaml` for the flag the log complains about.
</details>

<details><summary>Task 2 hints</summary>

1. The kubelet recreates a static pod when its file changes.
2. `kubectl get pod kube-scheduler-cp1 -n kube-system`
</details>

<details><summary>Task 3 hints</summary>

1. Pending pods are picked up as soon as the scheduler is back.
2. `kubectl get pods -n sched-lab -o wide`
</details>

<details><summary>Solution</summary>

```bash
kubectl get pods -n sched-lab
kubectl get pods -n kube-system
kubectl logs kube-scheduler-cp1 -n kube-system
sed -i 's/--bind-adress=/--bind-address=/' /etc/kubernetes/manifests/kube-scheduler.yaml
kubectl get pods -n sched-lab
```
</details>
