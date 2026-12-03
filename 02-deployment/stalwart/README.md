# Stalwart Mail Server Deployment

## Objective
Deploy Stalwart Mail Server in a documented, repeatable way.

## Environment

| Item | Value |
|---|---|
| Version | |
| OS / version | |
| FQDN | mail.example.com |
| IP (lab) | 192.168.100.x |
| RAM / CPU / disk | |
| Mail store location | |
| Single-server or multi-server | |

## Pre-install
- [ ] Completed `01-prerequisites/README.md`
- [ ] Snapshot or backup of the VM taken
- [ ] Vendor documentation for this exact version opened (see `docs/references.md`)

## Installation steps
> **Fill in:** exact commands you ran, in order, with the output that mattered.

```bash
# step 1
```

## Post-install configuration
- [ ] Domain created
- [ ] Admin account secured
- [ ] TLS certificate installed (`04-tls-certificates/`)
- [ ] DKIM key generated and published (`03-dns-and-deliverability/`)
- [ ] Firewall ports opened
- [ ] SELinux context/boolean issues resolved (if enforcing)
- [ ] Backup configured (`07-backup-restore/`)
- [ ] Monitoring configured (`08-monitoring-logging/`)

## Verification

```bash
./scripts/mail-diag.sh example.com mail.example.com
ss -tulnp | grep -E ':(25|465|587|143|993|443)\b'
```

- [ ] Send test mail internal → internal
- [ ] Send test mail internal → external
- [ ] Receive test mail external → internal
- [ ] Webmail login works
- [ ] IMAP/SMTP client login works

## Known issues
| Date | Issue | Fix |
|---|---|---|

## Lessons learned
> **Fill in.**
