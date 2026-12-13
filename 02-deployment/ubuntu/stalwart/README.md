# Stalwart on Ubuntu

> Status: **not installed yet.** Fill each section from the real run (commands, real output, screenshots in [`screenshots/`](screenshots/)), the same way as [`01-prerequisites/ubuntu/`](../../../01-prerequisites/ubuntu/README.md).

## Objective
Install Stalwart on `mail02-ubuntu` in a documented, repeatable way.

## Environment

| Item | Value |
|---|---|
| VM | `mail02-ubuntu` |
| OS | Ubuntu 22.04.5 LTS |
| FQDN | `mail02.lab.example.com` |
| IP (lab) | `192.168.1.159` |
| Restore point | Snapshot `01-base-clean` |
| Stalwart version | |
| Data path | `/opt/stalwart` |
| Admin port | 8080 |
| Install date | |

## Pre-install
- [ ] `01-prerequisites/ubuntu` done ([checklist](../../../01-prerequisites/ubuntu/README.md))
- [ ] Snapshot taken / restore point known (`01-base-clean`)
- [ ] Vendor documentation for this exact version opened (see [`docs/references.md`](../../../docs/references.md))
- [ ] Port 8080 (setup wizard) must **not** be reachable from the internet; allow it only from the admin network.
- [ ] Stalwart expects `autoconfig`, `autodiscover` and `mta-sts` names under the domain; add them to dnsmasq first.
- [ ] The install script raises the open-file limit to 65536; check it if you start the service another way.
- [ ] AppArmor: watch `journalctl -k | grep -i apparmor` after install for denials.

## Installation steps
> **Fill in:** exact commands you ran, in order, with the output that mattered and a screenshot for each step.

```bash
# step 1
```

## Post-install configuration
- [ ] Domain `lab.example.com` created
- [ ] Admin account secured
- [ ] Admin port 8080 allowed only from the admin network:
  ```bash
  sudo ufw allow from 192.168.1.0/24 to any port 8080 proto tcp
  sudo ufw status numbered
  ```
- [ ] AppArmor (`sudo aa-status`) checked after install, no denials
- [ ] TLS certificate installed ([`04-tls-certificates/`](../../../04-tls-certificates/README.md))
- [ ] DKIM key generated and published ([`03-dns-and-deliverability/`](../../../03-dns-and-deliverability/README.md))
- [ ] Backup configured ([`07-backup-restore/`](../../../07-backup-restore/README.md))
- [ ] Monitoring configured ([`08-monitoring-logging/`](../../../08-monitoring-logging/README.md))
- [ ] External port check from Kali (second half of prerequisites item 9):
  ```bash
  nc -vz 192.168.1.159 25 465 587 993 995 443   # expected: every port "open"
  nc 192.168.1.159 25                           # expected: "220 ... ESMTP" banner, then type QUIT
  ```
- [ ] New snapshot after a working install

## Verification

```bash
sudo systemctl status stalwart
sudo ss -tulnp | grep -E ':(25|465|587|143|993|110|995|443|8080)\b'
# from Kali (full health check):
./scripts/mail-diag.sh lab.example.com mail02.lab.example.com
```

- [ ] Send test mail internal → internal
- [ ] Send test mail internal → external
- [ ] Receive test mail external → internal
- [ ] Webmail login works
- [ ] IMAP/SMTP client login works

## Known issues

| Date | Issue | Cause | Fix |
|---|---|---|---|

## Lessons learned
> **Fill in.**
