# Digest pinning: one image reference is malformed

**Track:** CKS, CKAD · **Level:** Intermediate · **Time:** 12 min · **Namespace:** `supply-lab`

The release policy for `supply-lab` says every image must be pinned by digest, never by a mutable tag. Deployment `api` was already pinned but its pods will not start: someone copied the digest by hand. Deployment `worker` still uses `nginx:latest`. The approved digests are in `/root/release/digests.txt` (one line per workload, format `name image@sha256:...`).

## Tasks

1. **Find why the `api` pods do not start** — 
2. **`api` pinned to the approved digest and Ready** — 
3. **`worker` pinned to its approved digest** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl get pods -n supply-lab` and `kubectl describe pod` on one `api` pod.
2. The status is `InvalidImageName` and the event says the reference could not be parsed.
</details>

<details><summary>Task 2 hints</summary>

1. `cat /root/release/digests.txt`, then `kubectl set image deploy/api api=<reference> -n supply-lab`.
</details>

<details><summary>Task 3 hints</summary>

1. Same command for `worker`, with its own line from the file.
</details>

<details><summary>Solution</summary>

```bash
kubectl get pods -n supply-lab
cat /root/release/digests.txt
kubectl set image deploy/api api=nginx@sha256:a1b2c3d4e5f60718a1b2c3d4e5f60718a1b2c3d4e5f60718a1b2c3d4e5f60718 -n supply-lab
kubectl set image deploy/worker worker=nginx@sha256:0f1e2d3c4b5a69780f1e2d3c4b5a69780f1e2d3c4b5a69780f1e2d3c4b5a6978 -n supply-lab
kubectl get pods -n supply-lab
```
</details>
