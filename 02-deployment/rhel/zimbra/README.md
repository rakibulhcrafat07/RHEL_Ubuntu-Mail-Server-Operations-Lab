# Zimbra on RHEL

> Status: **not installed yet.** Fill each section from the real run (commands, real output, screenshots in [`screenshots/`](screenshots/)), the same way as [`01-prerequisites/rhel/`](../../../01-prerequisites/rhel/README.md).

## Objective
Install Zimbra on `mail01-rhel9` in a documented, repeatable way.

## Environment

| Item | Value |
|---|---|
| VM | `mail01-rhel9` |
| OS | RHEL 9.9 |
| FQDN | `mail01.lab.example.com` |
| IP (lab) | `192.168.1.126` |
| Restore point | Snapshot `01-prereq-done` |
| Zimbra version | |
| Data path | `/opt/zimbra` |
| Admin port | 7071 |
| Install date | |

## Pre-install
- [ ] `01-prerequisites/rhel` done ([checklist](../../../01-prerequisites/rhel/README.md))
- [ ] Snapshot taken / restore point known (`01-prereq-done`)
- [ ] Vendor documentation for this exact version opened (see [`docs/references.md`](../../../docs/references.md))
- [ ] Zimbra installs its own DNS cache. dnsmasq already holds port 53 on this VM: decide before install (say **No** to the Zimbra DNS cache, or move dnsmasq).
- [ ] Do not create the `zimbra` user yourself; the installer does it.
- [ ] Disable/remove Postfix if present: `sudo systemctl disable --now postfix`.
- [ ] SELinux: Zimbra docs require it disabled only for the offline license daemon. Record the mode you used and why.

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
  sudo firewall-cmd --permanent --add-rich-rule='rule family=ipv4 source address=192.168.1.0/24 port port=7071 protocol=tcp accept'
  sudo firewall-cmd --reload
  sudo firewall-cmd --list-all
  ```
- [ ] SELinux (`getenforce`) checked after install, no denials
- [ ] TLS certificate installed ([`04-tls-certificates/`](../../../04-tls-certificates/README.md))
- [ ] DKIM key generated and published ([`03-dns-and-deliverability/`](../../../03-dns-and-deliverability/README.md))
- [ ] Backup configured ([`07-backup-restore/`](../../../07-backup-restore/README.md))
- [ ] Monitoring configured ([`08-monitoring-logging/`](../../../08-monitoring-logging/README.md))
- [ ] External port check from Kali (second half of prerequisites item 9):
  ```bash
  nc -vz 192.168.1.126 25 465 587 993 995 443   # expected: every port "open"
  nc 192.168.1.126 25                           # expected: "220 ... ESMTP" banner, then type QUIT
  ```
- [ ] New snapshot after a working install

## Verification

```bash
sudo su - zimbra -c "zmcontrol status"
sudo ss -tulnp | grep -E ':(25|465|587|143|993|110|995|443|7071)\b'
# from Kali (full health check):
./scripts/mail-diag.sh lab.example.com mail01.lab.example.com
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
