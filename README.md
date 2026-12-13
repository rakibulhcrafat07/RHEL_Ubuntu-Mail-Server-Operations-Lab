# RHEL & Ubuntu Mail Server Operations Lab

Deployment, onboarding, operations and troubleshooting runbooks for self-hosted mail platforms: **Zimbra**, **Carbonio** and **Stalwart**, practiced on both **RHEL 9** and **Ubuntu 22.04**. Every result is from a real lab run, with screenshots.

## Lab servers

| VM | OS | FQDN | IP (lab) | vCPU / RAM / disk | Snapshot | Status |
|---|---|---|---|---|---|---|
| `mail01-rhel9` | RHEL 9.9 | `mail01.lab.example.com` | `192.168.1.126` | 4 / 8 GB / 80 GB | `01-prereq-done` | Prerequisites done; kept for RHCSA practice |
| `mail02-ubuntu` | Ubuntu 22.04.5 LTS | `mail02.lab.example.com` | `192.168.1.159` | 4 / 16 GB / 80 GB | `01-base-clean` | Carbonio CE 26.9.3: complete for mail (final) |

Host: Windows PC with VirtualBox (bridged network). No public domain yet: each VM runs `dnsmasq` as lab DNS for `lab.example.com` (A, MX, PTR). Topology: [`docs/architecture.md`](docs/architecture.md).

Every document follows one rule: **Objective → Steps → Verification → Troubleshooting → Lessons learned.**

## Repository map

| Folder | Content |
|---|---|
| `01-prerequisites/` | Pre-deployment checklist, split into [`ubuntu/`](01-prerequisites/ubuntu/README.md) and [`rhel/`](01-prerequisites/rhel/README.md) |
| `02-deployment/` | Platform installs: [Carbonio on Ubuntu](02-deployment/ubuntu/carbonio/README.md) (done), Stalwart (planned) |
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

1. After each real task, write the steps, real output and screenshots into **that folder's `README.md`** (screenshots in a `screenshots/` subfolder next to it).
2. Use **sanitized** details only (see `SANITIZATION.md`); grey out account names, MAC addresses and machine IDs in screenshots.
3. Add one line to `CHANGELOG.md` and one row to `docs/case-log.md`.
4. Commit: `troubleshooting: add queue-stuck case (deferred, DNS timeout)`.

## Status

- [x] 01-prerequisites: [Ubuntu](01-prerequisites/ubuntu/README.md) and [RHEL](01-prerequisites/rhel/README.md), complete (item 13 separate mail volume skipped by choice)
- [x] 02-deployment: [Carbonio CE on Ubuntu](02-deployment/ubuntu/carbonio/README.md) (final: complete for mail; chat/video unresolved, stopped by choice)
- [ ] 02-deployment: Stalwart on Ubuntu (mail03, planned)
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
