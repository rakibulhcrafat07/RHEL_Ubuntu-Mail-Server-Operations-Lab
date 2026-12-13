# Zimbra on Ubuntu

> Status: **not installed yet.** Fill each section from the real run (commands, real output, screenshots in [`screenshots/`](screenshots/)), the same way as [`01-prerequisites/ubuntu/`](../../../01-prerequisites/ubuntu/README.md).

## Objective
Install Zimbra on `mail02-ubuntu` in a documented, repeatable way.

## Environment

| Item | Value |
|---|---|
| VM | `mail02-ubuntu` |
| OS | Ubuntu 22.04.5 LTS |
| FQDN | `mail02.lab.example.com` |
| IP (lab) | `192.168.1.159` |
| Restore point | Snapshot `01-base-clean` |
| Zimbra version | |
| Data path | `/opt/zimbra` |
| Admin port | 7071 |
| Install date | |

## Pre-install
- [ ] `01-prerequisites/ubuntu` done ([checklist](../../../01-prerequisites/ubuntu/README.md))
- [ ] Snapshot taken / restore point known (`01-base-clean`)
- [ ] Vendor documentation for this exact version opened (see [`docs/references.md`](../../../docs/references.md))
- [ ] Zimbra installs its own DNS cache. dnsmasq already holds port 53 on this VM: decide before install (say **No** to the Zimbra DNS cache, or move dnsmasq).
- [ ] Do not create the `zimbra` user yourself; the installer does it.
- [ ] Disable/remove Postfix if present: `sudo systemctl disable --now postfix`.
- [ ] AppArmor: note any denials in `journalctl -k | grep -i apparmor` during install.

## Installation steps
> **Fill in:** exact commands you ran, in order, with the output that mattered and a screenshot for each step.

```bash
# step 1
```

## Post-install configuration
- [ ] Domain `lab.example.com` created
- [ ] Admin account secured
- [ ] Admin port 7071 allowed only from the admin network:
  ```bash
  sudo ufw allow from 192.168.1.0/24 to any port 7071 proto tcp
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
sudo su - zimbra -c "zmcontrol status"
sudo ss -tulnp | grep -E ':(25|465|587|143|993|110|995|443|7071)\b'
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
