# kubectl: certificate has expired

> **Partly simulator-based.** This lab uses things a plain kind cluster cannot reproduce (node shell access, control-plane faults, or host files). Setup creates what it can; checks marked `simulator-only` always pass here, so rely on the task text and your own `kubectl` verification. Host files are written under `$HOME/`.

**Track:** CKA · **Level:** Advanced · **Time:** 12 min · **Namespace:** `shop`

Every `kubectl` call now fails with an x509 expiry error — the control-plane certificates reached their one-year limit. Log in to the control-plane node, check, renew, and restart the components so the API comes back.

## Tasks

1. **Check certificate expiry on cp1** — 
2. **Renew all certificates** — 
3. **Restart control-plane components; kubectl works** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `ssh cp1 'sudo kubeadm certs check-expiration'`
2. kubectl itself is dead, so use ssh.
3. Look for `<invalid>` residual time.
</details>

<details><summary>Task 2 hints</summary>

1. `ssh cp1 'sudo kubeadm certs renew all'`
2. Renewal alone is not enough — read the last line of output.
3. Check again with check-expiration.
</details>

<details><summary>Task 3 hints</summary>

1. The static pods must reload the new certs.
2. `ssh cp1 'sudo systemctl restart kubelet'` (kubelet restarts the static pods).
3. `kubectl get nodes` should answer again.
</details>

<details><summary>Solution</summary>

```bash
ssh cp1 'sudo kubeadm certs check-expiration'
ssh cp1 'sudo kubeadm certs renew all'
ssh cp1 'sudo systemctl restart kubelet'
kubectl get nodes
```
</details>
