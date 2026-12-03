# Slow Webmail / IMAP

## Diagnosis

```bash
uptime; top -b -n1 | head -15
free -h
vmstat 1 5                  # high 'wa' = disk wait, high 'si/so' = swapping
iostat -x 1 3               # needs the sysstat package
df -h
dig example.org @<resolver> | grep 'Query time'
POSTQUEUE=postqueue ./scripts/queue-report.sh
```

| Finding | Cause | Fix |
|---|---|---|
| High load, high iowait | Slow or saturated disk | Move mail store to faster storage; check backup jobs overlapping business hours |
| Swapping | Not enough RAM / heap too small | Add RAM, tune application memory |
| Huge queue | Spam run or remote outage | `03-queue-stuck-deferred.md` |
| Slow DNS lookups | Resolver issue | Fix or change resolver |
| One mailbox is huge | Mailbox size | Archive/clean, quota policy |
| Slow only at certain hours | Scheduled backup/indexing | Reschedule jobs |

## Verification
Load normal, webmail response normal, queue small.

## Real cases
> **Fill in.**

## RHCSA skills practiced
Process and memory inspection, swap, journald. See `10-rhcsa-practice/` Tasks 2, 10.
