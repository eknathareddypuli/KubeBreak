# Linux: answer questions from an access log

**Track:** CKA · **Level:** Beginner · **Time:** 8 min · **Namespace:** `default`

`/var/log/access.log` has one request per line: client, method, path, status. Put the **number of requests that returned status 500** into `/home/student/five-hundreds.txt`, and the **list of distinct client addresses that caused a 500** (sorted, one per line) into `/home/student/bad-clients.txt`.

## Tasks

1. **`five-hundreds.txt` holds the number 3** — 
2. **`bad-clients.txt` holds exactly one address: 10.0.0.2** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `grep -c " 500$" /var/log/access.log`
2. The status is the last field on every line.
</details>

<details><summary>Task 2 hints</summary>

1. `grep " 500$" /var/log/access.log | cut -d" " -f1 | sort | uniq`
</details>

<details><summary>Solution</summary>

```bash
grep -c " 500$" /var/log/access.log > /home/student/five-hundreds.txt
grep " 500$" /var/log/access.log | cut -d" " -f1 | sort | uniq > /home/student/bad-clients.txt
```
</details>
