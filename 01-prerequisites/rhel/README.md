# Pre-deployment Checklist: RHEL

Use this before installing a mail platform on RHEL 8/9. Record each real run as a lab record in this folder, the same way as [`../ubuntu/lab-record-mail02.md`](../ubuntu/lab-record-mail02.md).

> Status: RHEL lab VM (`mail01-rhel9`) not built yet. No results recorded.

## Checklist

| # | Item | Verification command | Done |
|---|---|---|---|
| 1 | OS and version supported by the chosen platform | `cat /etc/os-release` | [ ] |
| 2 | Hostname is a FQDN | `hostnamectl --static` / `hostname -f` | [ ] |
| 3 | `/etc/hosts` has `IP  FQDN  short-name` | `getent hosts $(hostname -f)` | [ ] |
| 4 | A record resolves to the server IP | `dig +short A mail.example.com` | [ ] |
| 5 | MX record points to the FQDN | `dig +short MX example.com` | [ ] |
| 6 | PTR (reverse DNS) matches the FQDN | `dig +short -x <IP>` | [ ] |
| 7 | Time sync running | `chronyc tracking` | [ ] |
| 8 | Resolver works and is fast | `dig example.com @<resolver>` | [ ] |
| 9 | Required ports reachable from outside | `./scripts/mail-diag.sh example.com` (from another host) | [ ] |
| 10 | Outbound port 25 not blocked by upstream | `timeout 5 bash -c '</dev/tcp/<remote-mx>/25' && echo open` | [ ] |
| 11 | Firewall rules set | `sudo firewall-cmd --list-all` | [ ] |
| 12 | SELinux mode known (enforcing/permissive/disabled per vendor guidance) | `getenforce` | [ ] |
| 13 | Separate volume for mail store, free space checked | `lsblk`, `df -h` | [ ] |
| 14 | RAM / CPU meet vendor minimums | `free -h`, `nproc` | [ ] |
| 15 | Backup target decided | `ls -ld <backup-path>` | [ ] |
| 16 | Locale is `en_US.UTF-8` (Zimbra, Carbonio) | `locale \| grep LANG` | [ ] |

## Common commands

```bash
# Register (needed before dnf can install anything)
sudo subscription-manager register
sudo dnf -y update

# Hostname
sudo hostnamectl set-hostname mail.example.com

# Static IP
nmcli con show
sudo nmcli con mod <con-name> ipv4.method manual ipv4.addresses <IP>/24 \
     ipv4.gateway <gateway> ipv4.dns <dns>
sudo nmcli con up <con-name>

# Time
sudo systemctl enable --now chronyd

# Firewall
sudo firewall-cmd --permanent --add-service={smtp,smtps,smtp-submission,imap,imaps,pop3,pop3s,http,https}
sudo firewall-cmd --reload

# Locale
sudo dnf -y install glibc-langpack-en && sudo localectl set-locale LANG=en_US.UTF-8
```

## Lab records

| Server | OS | Date | Record |
|---|---|---|---|
| mail01 | RHEL 9 | | Not built yet |
