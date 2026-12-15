# Fix the failed API-server checks from a CIS scan

**Track:** CKS · **Level:** Advanced · **Time:** 12 min · **Namespace:** `bench`

A benchmark report (`/home/student/bench.txt`) lists three FAILed checks on the kube-apiserver: authorization mode, anonymous access and profiling. Fix them in `/etc/kubernetes/manifests/kube-apiserver.yaml` without removing the TLS flags.

## Tasks

1. **Authorization mode `Node,RBAC`** — 
2. **Disable anonymous authentication** — 
3. **Turn profiling off** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `--authorization-mode=AlwaysAllow` lets every request through.
2. Use `Node,RBAC`.
3. `sed -i` on that single line.
</details>

<details><summary>Task 2 hints</summary>

1. `--anonymous-auth=false`
2. Anonymous requests then get 401 instead of being mapped to `system:anonymous`.
3. Health probes use their own path.
</details>

<details><summary>Task 3 hints</summary>

1. `--profiling=false`
2. Profiling exposes debug endpoints and heap data.
3. Re-read `bench.txt` to confirm nothing else FAILs.
</details>

<details><summary>Solution</summary>

```bash
cat /home/student/bench.txt
cp /etc/kubernetes/manifests/kube-apiserver.yaml /home/student/kube-apiserver.yaml.bak
sed -i 's/--authorization-mode=AlwaysAllow/--authorization-mode=Node,RBAC/' /etc/kubernetes/manifests/kube-apiserver.yaml
sed -i 's/--anonymous-auth=true/--anonymous-auth=false/' /etc/kubernetes/manifests/kube-apiserver.yaml
sed -i 's/--profiling=true/--profiling=false/' /etc/kubernetes/manifests/kube-apiserver.yaml
```
</details>
