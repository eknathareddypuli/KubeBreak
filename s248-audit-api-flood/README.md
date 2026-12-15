# Audit log hunt: who is flooding the API server?

**Track:** CKS, CKA · **Level:** Advanced · **Time:** 15 min · **Namespace:** `metrics`

The API server is slow. The audit log is in `/home/student/audit.log` (one request per line, `user=` names the caller). Find which ServiceAccount makes by far the most requests, write **just its short name** (the part after the last colon) to `/home/student/offender.txt`, then stop the flood: its Deployment polls every 1 second (`POLL_INTERVAL`); set it to 60. Keep the pod running.

## Tasks

1. **`/home/student/offender.txt` names the noisy ServiceAccount** — 
2. **`POLL_INTERVAL` is 60 and the pod stays Ready** — 

## Run

```bash
./setup.sh   # create the broken environment
# ...fix it with kubectl...
./check.sh   # grade your work
./reset.sh   # remove everything
```

## Hints

<details><summary>Task 1 hints</summary>

1. `awk '{print $2}' /home/student/audit.log | sort | uniq -c | sort -rn`
2. Take the part after the last colon, e.g. with `cut -d: -f4`.
3. `echo NAME > /home/student/offender.txt`
</details>

<details><summary>Task 2 hints</summary>

1. `kubectl set env deployment/scraper POLL_INTERVAL=60 -n metrics`
</details>

<details><summary>Solution</summary>

```bash
awk '{print $2}' /home/student/audit.log | sort | uniq -c | sort -rn
echo scraper > /home/student/offender.txt
kubectl set env deployment/scraper POLL_INTERVAL=60 -n metrics
```
</details>
