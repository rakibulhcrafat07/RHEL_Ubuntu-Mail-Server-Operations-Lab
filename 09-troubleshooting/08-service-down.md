# Service Down / Will Not Start

## Symptom
Webmail unreachable, ports closed, or a platform service shows stopped.

## Diagnosis

```bash
ss -tulnp | grep -E ':(25|465|587|143|993|443)\b'
df -h; free -h
journalctl -k | grep -i -E 'oom|out of memory' | tail
getenforce; ausearch -m avc -ts recent 2>/dev/null | tail
chronyc tracking
```

### Platform status

| Platform | Command |
|---|---|
| Zimbra | `su - zimbra -c "zmcontrol status"` |
| Carbonio | `su - zextras -c "zmcontrol status"` and `systemctl list-units 'carbonio*'` |
| Stalwart | `systemctl status <stalwart service>`; `journalctl -u <stalwart service> -n 100` |

```bash
# Restart (Zimbra example)
su - zimbra -c "zmcontrol restart"
```

| Finding | Cause | Fix |
|---|---|---|
| Out-of-memory in kernel log | Not enough RAM / swap | Add RAM, tune, add swap |
| Disk full | Store/log full | `07-disk-full-mailstore.md` |
| AVC denials | SELinux context/boolean | Fix context (`restorecon`) or boolean; do not leave SELinux disabled without a reason |
| Wrong time / big drift | NTP stopped | `systemctl restart chronyd` |
| Hostname or DNS changed | FQDN no longer resolves | Fix `/etc/hosts` and DNS, then restart |
| Port already in use | Another daemon on the port | `ss -tulnp`, stop the conflicting service |

## Verification
All services running, ports listening, test send/receive passes.

## Real cases
> **Fill in.**

## RHCSA skills practiced
systemd, SELinux, chrony, journald, swap. See `10-rhcsa-practice/` Tasks 2, 3, 8, 10, 11.
