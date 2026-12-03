# Troubleshooting Index

Start from the symptom.

| Symptom | Runbook |
|---|---|
| User cannot send mail | `01-cannot-send.md` |
| Mail from outside is not arriving | `02-cannot-receive.md` |
| Mail stuck in queue / deferred | `03-queue-stuck-deferred.md` |
| Mail goes to spam, bounces with reputation error, IP blacklisted | `04-delivered-to-spam-blacklisted.md` |
| Login fails (webmail / IMAP / SMTP auth) | `05-login-auth-failed.md` |
| Certificate warning or expired | `06-cert-expired-or-invalid.md` |
| Disk full / mail store full | `07-disk-full-mailstore.md` |
| Service down or will not start | `08-service-down.md` |
| Slow webmail / IMAP | `09-slow-performance.md` |

## First 5 minutes (any problem)

```bash
hostname -f; date; uptime
df -h; free -h
ss -tulnp | grep -E ':(25|465|587|143|993|443)\b'
./scripts/mail-diag.sh example.com mail.example.com
./scripts/queue-report.sh
```

## Log locations (confirm on your server)

| Platform | Mail log | Application log |
|---|---|---|
| Zimbra | `/var/log/zimbra.log` | `/opt/zimbra/log/mailbox.log`, `audit.log` |
| Carbonio | `/var/log/carbonio.log` | `/opt/zextras/log/mailbox.log` |
| Stalwart | `journalctl -u <service>` | config-defined |

Zimbra and Carbonio CLI commands run as the service user: `su - zimbra` / `su - zextras`. Carbonio uses `carbonio prov` where Zimbra uses `zmprov`.

## SMTP reply codes

| Code | Meaning | Typical action |
|---|---|---|
| 4xx | Temporary failure | Wait; check DNS, greylisting, remote availability |
| 5xx | Permanent failure | Read the text; fix cause; do not just retry |
| 550 5.7.1 | Policy / reputation / SPF rejection | `04-delivered-to-spam-blacklisted.md` |
| 554 5.7.1 Relay access denied | Not authenticated or not in trusted networks | `01-cannot-send.md` |

## Adding a real case
Copy `../templates/runbook-template.md`, fill it in, and add a row to `../docs/case-log.md`.
