# RHEL Mail Server Operations Lab

Deployment, onboarding, operations and troubleshooting runbooks for self-hosted mail platforms: **Zimbra**, **Carbonio** and **Stalwart**.

Every document follows one rule: **Objective → Steps → Verification → Troubleshooting → Lessons learned.**

## Repository map

| Folder | Content |
|---|---|
| `01-prerequisites/` | Pre-deployment checklist (FQDN, DNS, time, ports, sizing) |
| `02-deployment/` | Per-platform deployment records + comparison |
| `03-dns-and-deliverability/` | MX, SPF, DKIM, DMARC, PTR with verification |
| `04-tls-certificates/` | Certificate issue, deploy, renew, expiry monitoring |
| `05-onboarding/` | New domain, new user, client setup, migration, offboarding |
| `06-security-hardening/` | Hardening checklist |
| `07-backup-restore/` | Backup strategy and restore tests |
| `08-monitoring-logging/` | What to monitor, log locations, alert thresholds |
| `09-troubleshooting/` | Symptom-based runbooks (start at its README) |
| `10-rhcsa-practice/` | RHCSA objectives practiced on mail-server tasks |
| `docs/` | Architecture, references, sanitized case log |
| `scripts/` | Diagnostic and automation scripts |
| `templates/` | Runbook, incident report, onboarding ticket templates |

## Quick start

```bash
# DNS / port / TLS health check for a domain
chmod +x scripts/*.sh
DKIM_SELECTOR=<selector> ./scripts/mail-diag.sh example.com mail.example.com
```

## How to keep this repo updated

1. After each real task, copy the matching file from `templates/` into the right folder.
2. Fill it in with **sanitized** details (see `SANITIZATION.md`).
3. Add one line to `CHANGELOG.md` and one row to `docs/case-log.md`.
4. Commit: `troubleshooting: add queue-stuck case (deferred, DNS timeout)`.

## Status

- [ ] 01-prerequisites
- [ ] 02-deployment: Zimbra
- [ ] 02-deployment: Carbonio
- [ ] 02-deployment: Stalwart
- [ ] 03-dns-and-deliverability
- [ ] 04-tls-certificates
- [ ] 05-onboarding
- [ ] 06-security-hardening
- [ ] 07-backup-restore
- [ ] 08-monitoring-logging
- [ ] 09-troubleshooting (add real cases)
- [ ] 10-rhcsa-practice

## License

MIT
