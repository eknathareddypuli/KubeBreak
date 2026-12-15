# Writes fail with "database space exceeded"

> **Partly simulator-based.** This lab uses things a plain kind cluster cannot reproduce (node shell access, control-plane faults, or host files). Setup creates what it can; checks marked `simulator-only` always pass here, so rely on the task text and your own `kubectl` verification. Host files are written under `$HOME/`.

**Track:** CKA · **Level:** Advanced · **Time:** 15 min · **Namespace:** `etcd-lab`

Reads work, but every create, apply or delete fails with `etcdserver: mvcc: database space exceeded`. etcd has hit its storage quota and raised a NOSPACE alarm. Free the space the supported way and clear the alarm so the cluster accepts writes again. Prove it by creating the ConfigMap `ok` in `etcd-lab`.

## Tasks

1. **Read the current revision and the alarm** — 
2. **Defragment and clear the alarm** — 
3. **Create the ConfigMap `ok` in `etcd-lab`** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `etcdctl endpoint status --write-out=json` shows `revision` and `dbSize`.
2. `etcdctl alarm list`
</details>

<details><summary>Task 2 hints</summary>

1. `etcdctl defrag` shrinks the file only after compaction.
2. `etcdctl alarm disarm` is refused while the database is still over quota.
</details>

<details><summary>Task 3 hints</summary>

1. `kubectl create configmap ok -n etcd-lab --from-literal=a=b`
</details>

<details><summary>Solution</summary>

```bash
etcdctl endpoint status --write-out=json
etcdctl alarm list
etcdctl compact 48210
etcdctl defrag
etcdctl alarm disarm
kubectl create configmap ok -n etcd-lab --from-literal=a=b
```
</details>
