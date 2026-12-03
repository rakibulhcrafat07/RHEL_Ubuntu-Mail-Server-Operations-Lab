# Disk Full / Mail Store Full

## Symptom
Services fail, mail rejected or deferred with `No space left on device`.

## Diagnosis

```bash
df -h
df -i                                     # inode exhaustion looks the same
du -xh --max-depth=1 /opt 2>/dev/null | sort -h | tail
du -xh --max-depth=1 /var 2>/dev/null | sort -h | tail
journalctl --disk-usage
```

| Biggest consumer | Fix |
|---|---|
| Logs | Rotate/compress/delete old logs; `journalctl --vacuum-size=500M` |
| Mail queue | Resolve cause: `03-queue-stuck-deferred.md` |
| Mail store | Extend volume (below) or reduce quotas/archive |
| Old backups / exports on the same disk | Move offsite, delete |

## Extend an LVM volume online (XFS or ext4)

```bash
vgs; lvs
lvextend -r -L +10G /dev/vg_mail/lv_store    # -r grows the filesystem too
df -h /opt
```
If the VG has no free space: add a disk, `pvcreate /dev/sdX`, `vgextend vg_mail /dev/sdX`, then extend.

## After freeing space
Restart failed services and flush the queue (`08-service-down.md`, `postqueue -f`).

## Verification
`df -h` below 80 %, services running, test mail delivered.

## Prevention
Separate volume for the mail store, disk alerts at 80/90 % (`08-monitoring-logging/`).

## Real cases
> **Fill in.**

## RHCSA skills practiced
LVM, XFS, fstab, online resize. See `10-rhcsa-practice/` Tasks 1, 2.
