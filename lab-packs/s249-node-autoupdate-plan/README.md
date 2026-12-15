# Node auto-updates and a network setting: stage the rollout

**Track:** CKA · **Level:** Advanced · **Time:** 12 min · **Namespace:** `ops`

Two host config files sit in `/home/student/node-config/`: `20auto-upgrades` lets nodes patch and reboot on their own, and `networkd.conf` has `ManageForeignRoutes=yes`, which makes systemd-networkd delete routes the CNI added after a reload. Change the plan so that: automatic upgrades are **off** (`Unattended-Upgrade "0"`), `ManageForeignRoutes=no`, and nodes are labelled for a staged rollout: `worker1` gets `upgrade-wave=1`, `worker2` gets `upgrade-wave=2`.

## Tasks

1. **Automatic upgrades are off in `20auto-upgrades`** — 
2. **`networkd.conf` sets `ManageForeignRoutes=no`** — 
3. **`worker1` is wave 1 and `worker2` is wave 2** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `sed -i s/pattern/new/ file`
2. The value is the quoted number after `Unattended-Upgrade`.
</details>

<details><summary>Task 2 hints</summary>

1. Only that line changes; keep the `[Network]` header.
</details>

<details><summary>Task 3 hints</summary>

1. `kubectl label node worker1 upgrade-wave=1`
2. `kubectl get nodes -L upgrade-wave`
</details>

<details><summary>Solution</summary>

```bash
sed -i 's/Unattended-Upgrade "1"/Unattended-Upgrade "0"/' /home/student/node-config/20auto-upgrades
sed -i 's/ManageForeignRoutes=yes/ManageForeignRoutes=no/' /home/student/node-config/networkd.conf
kubectl label node worker1 upgrade-wave=1
kubectl label node worker2 upgrade-wave=2
```
</details>
