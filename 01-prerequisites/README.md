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
| 7 | Time sync running | `chronyc tracking` | [ ] |
| 8 | Resolver works and is fast | `dig example.com @<resolver>` | [ ] |
| 9 | Required ports reachable from outside | `./scripts/mail-diag.sh example.com` | [ ] |
| 10 | Outbound port 25 not blocked by upstream | `timeout 5 bash -c '</dev/tcp/<remote-mx>/25' && echo open` | [ ] |
| 11 | Firewall rules planned | `firewall-cmd --list-all` | [ ] |
| 12 | SELinux mode known (enforcing/permissive/disabled per vendor guidance) | `getenforce` | [ ] |
| 13 | Separate volume for mail store, free space checked | `lsblk`, `df -h` | [ ] |
| 14 | RAM / CPU meet vendor minimums | `free -h`, `nproc` | [ ] |
| 15 | Backup target decided | | [ ] |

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
