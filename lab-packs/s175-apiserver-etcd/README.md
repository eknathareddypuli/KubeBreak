# kubectl says connection refused: the API server is down

**Track:** CKA · **Level:** Advanced · **Time:** 15 min · **Namespace:** `apiserver-lab`

Every `kubectl` command ends with `The connection to the server cp1:6443 was refused`. Someone edited the API server manifest during a maintenance window. `kubectl` cannot help you now: use the container runtime tools on the node. Bring the API server back and prove it by scaling the `shop` Deployment in `apiserver-lab` to 3 replicas.

## Tasks

1. **Find out why the API server is not running** — 
2. **`kubectl` works again and the API server pod is Ready** — 
3. **Scale `shop` to 3 replicas to prove writes work** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `crictl ps -a` lists containers even when the API server is down.
2. `crictl logs <container id>` of the `kube-apiserver` entry (Exited).
3. The log mentions the address it cannot dial. Which port does etcd listen on? `grep listen-client /etc/kubernetes/manifests/etcd.yaml`
</details>

<details><summary>Task 2 hints</summary>

1. Static pods are recreated by the kubelet within a few seconds.
</details>

<details><summary>Task 3 hints</summary>

1. `kubectl scale deploy shop -n apiserver-lab --replicas=3`
</details>

<details><summary>Solution</summary>

```bash
crictl ps -a
crictl logs c3c383df01d18
grep listen-client /etc/kubernetes/manifests/etcd.yaml
sed -i 's#127.0.0.1:2381#127.0.0.1:2379#' /etc/kubernetes/manifests/kube-apiserver.yaml
kubectl scale deploy shop -n apiserver-lab --replicas=3
```
</details>
