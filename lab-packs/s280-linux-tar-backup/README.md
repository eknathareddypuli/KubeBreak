# Linux: back up a folder with tar and restore one file

**Track:** CKA · **Level:** Beginner · **Time:** 8 min · **Namespace:** `default`

Create a compressed archive of `/srv/app` at `/backup/app.tgz`. Then restore it into the empty folder `/restore` (use `-C`) so that `/restore/srv/app/conf/app.conf` exists. Check the archive contents with the list option before you rely on it.

## Tasks

1. **`/backup/app.tgz` exists** — 
2. **The archive is restored under `/restore`** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `mkdir -p /backup`
2. `tar -czf /backup/app.tgz /srv/app`
</details>

<details><summary>Task 2 hints</summary>

1. `tar -tzf /backup/app.tgz` lists the entries.
2. `tar -xzf /backup/app.tgz -C /restore`
</details>

<details><summary>Solution</summary>

```bash
mkdir -p /backup
tar -czf /backup/app.tgz /srv/app
tar -tzf /backup/app.tgz
tar -xzf /backup/app.tgz -C /restore
```
</details>
