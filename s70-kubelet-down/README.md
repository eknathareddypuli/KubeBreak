# Node NotReady: kubelet stopped

> **Partly simulator-based.** This lab uses things a plain kind cluster cannot reproduce (node shell access, control-plane faults, or host files). Setup creates what it can; checks marked `simulator-only` always pass here, so rely on the task text and your own `kubectl` verification. Host files are written under `$HOME/`.

**Track:** CKA · **Level:** Intermediate · **Time:** 10 min · **Namespace:** `shop`

`worker2` dropped to NotReady and its pods stopped being ready. Nobody changed anything in the cluster. Check the node, then log in and fix the node agent.

## Tasks

1. **Identify the broken node** — 
2. **Restart the kubelet on worker2** — 
3. **All web pods Ready again** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl get nodes`
2. `kubectl describe node worker2` — see Conditions.
3. Ready=Unknown means the kubelet stopped reporting.
</details>

<details><summary>Task 2 hints</summary>

1. `ssh worker2 'sudo systemctl status kubelet'`
2. `ssh worker2 'sudo systemctl start kubelet'`
3. Check `journalctl -u kubelet` if it does not stay up.
</details>

<details><summary>Task 3 hints</summary>

1. Give the node a moment to report.
2. `kubectl get pods -n shop -o wide`
3. Node conditions recover first, then pod readiness.
</details>

<details><summary>Solution</summary>

```bash
kubectl get nodes
kubectl describe node worker2
ssh worker2 'sudo systemctl status kubelet'
ssh worker2 'sudo systemctl start kubelet'
kubectl get nodes
```
</details>
