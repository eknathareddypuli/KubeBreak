# Inventory report: custom columns, sorted output and a jsonpath value

**Track:** CKA, CKAD · **Level:** Intermediate · **Time:** 12 min · **Namespace:** `inv`

The audit team wants three small files in `/home/student` for the pods in namespace `inv`. `images.txt`: a table with the columns NAME and IMAGE, one row per pod. `oldest.txt`: the pod names, oldest first, one per line, as `pod/<name>`. `node.txt`: only the name of the node that runs pod `api`, with nothing else in the file. No extra tools: use kubectl output options.

## Tasks

1. **`images.txt` has NAME and IMAGE columns** — 
2. **`oldest.txt` lists pods oldest first** — 
3. **`node.txt` holds only the node of `api`** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `-o custom-columns=NAME:.metadata.name,IMAGE:.spec.containers[0].image`
2. Redirect with `>` into `/home/student/images.txt`.
</details>

<details><summary>Task 2 hints</summary>

1. `--sort-by=.metadata.creationTimestamp` and `-o name`.
</details>

<details><summary>Task 3 hints</summary>

1. `kubectl get pod api -n inv -o jsonpath='{.spec.nodeName}'`
</details>

<details><summary>Solution</summary>

```bash
kubectl get pods -n inv -o custom-columns=NAME:.metadata.name,IMAGE:.spec.containers[0].image > images.txt
kubectl get pods -n inv --sort-by=.metadata.creationTimestamp -o name > oldest.txt
kubectl get pod api -n inv -o jsonpath='{.spec.nodeName}' > node.txt
cat node.txt
```
</details>
