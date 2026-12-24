# Linux: shared folder, private key, runnable script

> **Partly simulator-based.** This lab uses things a plain kind cluster cannot reproduce (node shell access, control-plane faults, or host files). Setup creates what it can; checks marked `simulator-only` always pass here, so rely on the task text and your own `kubectl` verification. Host files are written under `$HOME/`.

**Track:** CKA · **Level:** Beginner · **Time:** 8 min · **Namespace:** `default`

On this node: `/srv/shared` must be usable only by its owner and the `deploy` group (owner `root`, group `deploy`, no access for others, so mode 770 or stricter). The private key `/srv/keys/node.key` must be readable and writable by its owner only (600). The script `/srv/bin/backup.sh` must stay runnable by its owner and its group but not writable by the group and not accessible to others (750).

## Tasks

1. **`/srv/shared` is group `deploy` and mode 770 or stricter** — 
2. **`/srv/keys/node.key` is 600** — 
3. **`/srv/bin/backup.sh` is 750 or stricter, and is executable by its owner** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `chgrp deploy /srv/shared` or `chown root:deploy /srv/shared`
2. `chmod 770 /srv/shared`
</details>

<details><summary>Task 2 hints</summary>

1. `chmod 600 /srv/keys/node.key`
</details>

<details><summary>Task 3 hints</summary>

1. `chmod 750 /srv/bin/backup.sh`
2. A script needs the owner execute bit to run: `stat -c %a` should show 750.
</details>

<details><summary>Solution</summary>

```bash
chown root:deploy /srv/shared
chmod 770 /srv/shared
chmod 600 /srv/keys/node.key
chmod 750 /srv/bin/backup.sh
```
</details>
