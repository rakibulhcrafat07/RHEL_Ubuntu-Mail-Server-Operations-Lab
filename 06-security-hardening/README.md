# Security Hardening Checklist

## OS
- [ ] OS fully patched, patch schedule defined
- [ ] SSH: key-only, root login disabled
- [ ] SELinux mode matches vendor guidance (`getenforce`)
- [ ] firewalld: only required ports open (`firewall-cmd --list-all`)
- [ ] Admin interfaces reachable only from the management network
- [ ] fail2ban or equivalent for repeated authentication failures
- [ ] auditd enabled; logs forwarded to the log server
- [ ] Time sync (`chronyc tracking`)

## Mail service
- [ ] **Not an open relay** (test below)
- [ ] SMTP submission requires authentication
- [ ] Modern TLS only; valid certificate on every public port
- [ ] Strong password policy; forced change for temporary passwords
- [ ] Second factor for admin accounts where the platform supports it
- [ ] Outbound rate limits per account
- [ ] Spam and antivirus filtering active
- [ ] SPF, DKIM, DMARC published and passing

## Data
- [ ] Mail store on its own volume
- [ ] Backups tested by restore (`07-backup-restore/`)
- [ ] Private keys and certificates readable only by the service user

## Open relay test
From a host **outside** the trusted network:

```bash
swaks --to someone@external-domain.test --from forged@example.com --server mail.example.com --port 25
```

Expected: relay denied (`5xx`). Any accepted delivery is a critical finding.

## Evidence
> **Fill in:** before/after scan output (e.g. OpenSCAP report summary), sanitized.
