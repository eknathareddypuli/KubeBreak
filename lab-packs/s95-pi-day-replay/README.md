# Incident: the Pi-Day replay

> **Partly simulator-based.** This lab uses things a plain kind cluster cannot reproduce (node shell access, control-plane faults, or host files). Setup creates what it can; checks marked `simulator-only` always pass here, so rely on the task text and your own `kubectl` verification. Host files are written under `$HOME/`.

**Track:** CKA · **Level:** Expert · **Time:** 25 min · **Namespace:** `shop`

Incident rules: stabilise first, then fix root causes, change one thing at a time, and write down what you changed. **Inspired by public post-mortems (see the Field Guide).** After an upgrade, `kubectl` fails with an expired certificate. Once you are back in, pod creation is rejected by a dead admission webhook, and a leftover namespace is stuck Terminating. Three layers, in order.

## Tasks

1. **Layer 1: certificates renewed, kubectl works** — 
2. **Layer 2: restore the webhook backend** — 
3. **Layer 3: free the stuck namespace** — 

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
2. `ssh cp1 'sudo kubeadm certs renew all'` then restart the kubelet on cp1.
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl get events -n shop` mentions the webhook.
2. `kubectl scale deploy policy-hook -n policy --replicas=1` — keep the policy.
</details>

<details><summary>Task 3 hints</summary>

1. `kubectl get ns legacy -o yaml` → conditions.
2. Patch the finalizer of the ConfigMap to null.
</details>

<details><summary>Solution</summary>

```bash
ssh cp1 'sudo kubeadm certs check-expiration'
ssh cp1 'sudo kubeadm certs renew all'
ssh cp1 'sudo systemctl restart kubelet'
kubectl scale deploy policy-hook -n policy --replicas=1
kubectl patch cm stuck -n legacy --type=merge -p '{"metadata":{"finalizers":null}}'
kubectl get pods -n shop
```
</details>
