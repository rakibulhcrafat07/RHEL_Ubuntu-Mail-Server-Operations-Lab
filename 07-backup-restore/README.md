# Backup and Restore

## Objective
Recover mail service and data within an agreed RPO and RTO.

| Metric | Target |
|---|---|
| RPO (max data loss) | |
| RTO (max downtime) | |

## What to back up
- [ ] Mail store (messages)
- [ ] Platform configuration and directory/database data
- [ ] TLS certificates and private keys (encrypted storage)
- [ ] DKIM private keys
- [ ] DNS zone export
- [ ] Documentation: the install steps from `02-deployment/`

## Methods

| Method | Strength | Limit |
|---|---|---|
| VM snapshot | Fast, full-system | Not a substitute for off-host backup |
| LVM snapshot of the store volume | Consistent point-in-time view | Needs free VG space; quiesce services first |
| Platform export (per mailbox) | Granular restore | Slow for many mailboxes |
| Filesystem copy (`rsync`) | Simple, incremental | Consistency depends on service state |

```bash
# LVM snapshot example
lvcreate -s -n snap_mail -L 5G /dev/vg_mail/lv_mailstore
mount -o ro,nouuid /dev/vg_mail/snap_mail /mnt/snap     # nouuid is required for XFS
# ... copy off-host ...
umount /mnt/snap && lvremove -y /dev/vg_mail/snap_mail
```

## Restore test (run at least quarterly)
1. Restore to a separate VM
2. Start the service, log in with a test account
3. Verify mailbox content and message counts
4. Record the time taken against the RTO

| Date | Scope | Time taken | Result | Notes |
|---|---|---|---|---|

## Lessons learned
> **Fill in.**
