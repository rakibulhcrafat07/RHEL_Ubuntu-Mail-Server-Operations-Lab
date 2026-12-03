# Mail Not Arriving

## Symptom
External senders report bounces, or mail never shows up.

## Quick checks
1. Does the sender get a bounce? Read the code (4xx / 5xx).
2. Is the MX record correct and pointing to the right server?
3. Is port 25 open **from the internet**?

## Diagnosis

```bash
dig +short MX example.com
dig +short A mail.example.com
# From an external host:
timeout 5 bash -c '</dev/tcp/mail.example.com/25' && echo "25 open" || echo "25 closed"
# SMTP banner and STARTTLS
openssl s_client -starttls smtp -connect mail.example.com:25 -servername mail.example.com </dev/null

# Server side
ss -tulnp | grep ':25'
firewall-cmd --list-all
grep -i "<sender-or-recipient>" /var/log/zimbra.log | tail -50     # Carbonio: /var/log/carbonio.log
df -h        # full disk blocks reception
```

| Finding | Cause | Fix |
|---|---|---|
| MX wrong or stale | DNS change not propagated / wrong record | Fix MX, check TTL |
| Port 25 closed from outside | Firewall, NAT, upstream block | Open port, check upstream |
| `User unknown` | Mailbox/alias missing | Create it: `05-onboarding/02-new-user.md` |
| `Mailbox full` / over quota | Quota reached | Raise quota or clean mailbox |
| Rejected by own anti-spam | Policy / blocklist | Review spam log, allow-list carefully |
| Disk full | Store or /var full | `07-disk-full-mailstore.md` |
| Service down | MTA stopped | `08-service-down.md` |

## Verification
External test mail arrives; log shows `status=sent` for the final delivery.

## Real cases
> **Fill in.**

## RHCSA skills practiced
firewalld, DNS checks, `ss`. See `10-rhcsa-practice/` Tasks 0, 4.
