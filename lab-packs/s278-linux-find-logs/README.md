# Linux: find the log files and count the errors

**Track:** CKA · **Level:** Beginner · **Time:** 8 min · **Namespace:** `default`

An app wrote logs under `/srv/app` (several folders deep) next to other files. Write the **paths of every `.log` file** under `/srv/app` into `/home/student/logs.txt`, one per line, and write the **total number of lines that contain `ERROR`** across all of those log files into `/home/student/errors.txt` (just the number).

## Tasks

1. **`/home/student/logs.txt` lists the two `.log` files and nothing else** — 
2. **`/home/student/errors.txt` holds the number of ERROR lines in those two files** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `find /srv/app -name "*.log"`
2. Redirect with `>` into the file.
3. `web.log.1` ends in `.1`, so it does not match `*.log`.
</details>

<details><summary>Task 2 hints</summary>

1. `grep -c ERROR <file>` counts one file.
2. Add the two counts, or `cat` both files and pipe into `grep -c ERROR`.
</details>

<details><summary>Solution</summary>

```bash
find /srv/app -name "*.log" > /home/student/logs.txt
cat /srv/app/logs/web.log /srv/app/logs/db/db.log | grep -c ERROR > /home/student/errors.txt
```
</details>
