# Downward API: pass the node name and pod IP to the container

**Track:** CKAD · **Level:** Intermediate · **Time:** 10 min · **Namespace:** `down-lab`

The manifest `/root/agent/pod.yaml` defines Pod `agent` in `down-lab`. It must receive two environment variables from the Downward API: `NODE_NAME` (the node it runs on) and `POD_IP` (its own IP). The file has a typo in one `fieldPath` and the API server refuses it. Fix the file, create the pod, and read both values from inside the running container.

## Tasks

1. **Create the pod with both fields** — 
2. **Save the value of `NODE_NAME` from inside the pod to `/root/node.txt`** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `kubectl apply -f /root/agent/pod.yaml` and read the list of supported values in the error.
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl exec agent -n down-lab -- printenv NODE_NAME > /root/node.txt`
</details>

<details><summary>Solution</summary>

```bash
sed -i 's/spec.nodename/spec.nodeName/' /root/agent/pod.yaml
kubectl apply -f /root/agent/pod.yaml
kubectl wait --for=condition=Ready pod/agent -n down-lab
kubectl exec agent -n down-lab -- printenv NODE_NAME > /root/node.txt
```
</details>
