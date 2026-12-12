# Pre-deployment Checklist

## Objective
Confirm everything a mail platform needs **before** installing it.

## Checklist

| # | Item | Verification command | Done |
|---|---|---|---|
| 1 | OS and version supported by the chosen platform (check vendor docs) | `cat /etc/os-release` | [ ] |
| 2 | Hostname is a FQDN | `hostnamectl --static` / `hostname -f` | [ ] |
| 3 | `/etc/hosts` has `IP  FQDN  short-name` | `getent hosts $(hostname -f)` | [ ] |
| 4 | A record resolves to the server IP | `dig +short A mail.example.com` | [ ] |
| 5 | MX record points to the FQDN | `dig +short MX example.com` | [ ] |
| 6 | PTR (reverse DNS) matches the FQDN | `dig +short -x <IP>` | [ ] |
| 7 | Time sync running | RHEL: `chronyc tracking` · Ubuntu: `timedatectl` | [ ] |
| 8 | Resolver works and is fast | `dig example.com @<resolver>` | [ ] |
| 9 | Required ports reachable from outside | `./scripts/mail-diag.sh example.com` | [ ] |
| 10 | Outbound port 25 not blocked by upstream | `timeout 5 bash -c '</dev/tcp/<remote-mx>/25' && echo open` | [ ] |
| 11 | Firewall rules planned | RHEL: `firewall-cmd --list-all` · Ubuntu: `sudo ufw status verbose` | [ ] |
| 12 | MAC mode known: SELinux on RHEL, AppArmor on Ubuntu (per vendor guidance) | RHEL: `getenforce` · Ubuntu: `sudo aa-status` | [ ] |
| 13 | Separate volume for mail store, free space checked | `lsblk`, `df -h` | [ ] |
| 14 | RAM / CPU meet vendor minimums | `free -h`, `nproc` | [ ] |
| 15 | Backup target decided | `ls -ld <backup-path>` | [ ] |
| 16 | Locale is `en_US.UTF-8` (Zimbra, Carbonio) | `locale \| grep LANG` | [ ] |

## Lab records

Filled-in copies of this checklist, one per lab server:

| Server | OS | Record |
|---|---|---|
| mail02 | Ubuntu 22.04.5 | [`lab-record-mail02-ubuntu.md`](lab-record-mail02-ubuntu.md) |

## Ports reference

| Port | Protocol | Purpose |
|---|---|---|
| 25 | SMTP | Server-to-server mail |
| 465 | SMTPS | Client submission (implicit TLS) |
| 587 | Submission | Client submission (STARTTLS) |
| 143 / 993 | IMAP / IMAPS | Mailbox access |
| 110 / 995 | POP3 / POP3S | Mailbox access |
| 80 / 443 | HTTP / HTTPS | Webmail, ACME |

> Confirm which of these the chosen platform enables by default.

## Lessons learned
> **Fill in** after each deployment.
