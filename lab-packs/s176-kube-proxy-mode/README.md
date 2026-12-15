# kube-proxy crash-loops after a config change

**Track:** CKA · **Level:** Intermediate · **Time:** 12 min · **Namespace:** `kube-system`

After someone edited the `kube-proxy` ConfigMap, the `kube-proxy` DaemonSet pods in `kube-system` are in `CrashLoopBackOff`. Read the logs, repair the configuration and get the DaemonSet Ready again. Do not delete the DaemonSet.

## Tasks

1. **Read the kube-proxy logs and fix the mode in the ConfigMap** — 
2. **Every kube-proxy pod is Ready** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl get pods -n kube-system -l k8s-app=kube-proxy`
2. `kubectl logs ds/kube-proxy -n kube-system`
3. Valid modes are `iptables`, `ipvs` and (Windows) `kernelspace`.
</details>

<details><summary>Task 2 hints</summary>

1. Pods only read the ConfigMap at start. `kubectl rollout restart ds/kube-proxy -n kube-system` forces a new start.
</details>

<details><summary>Solution</summary>

```bash
kubectl get pods -n kube-system -l k8s-app=kube-proxy
kubectl logs ds/kube-proxy -n kube-system
kubectl get cm kube-proxy -n kube-system -o yaml | sed 's/ipvss/iptables/' | kubectl replace -f -
kubectl rollout restart ds/kube-proxy -n kube-system
kubectl get pods -n kube-system -l k8s-app=kube-proxy
```
</details>
