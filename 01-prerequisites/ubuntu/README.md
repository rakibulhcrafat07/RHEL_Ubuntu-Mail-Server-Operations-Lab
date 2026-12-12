# Pre-deployment Checklist: Ubuntu

Use this before installing a mail platform on Ubuntu LTS. Record each real run as a lab record in this folder (see [`lab-record-mail02.md`](lab-record-mail02.md)).

## Checklist

| # | Item | Verification command | Done |
|---|---|---|---|
| 1 | OS and version supported by the chosen platform | `cat /etc/os-release` | [ ] |
| 2 | Hostname is a FQDN | `hostnamectl --static` / `hostname -f` | [ ] |
| 3 | `/etc/hosts` has `IP  FQDN  short-name` (no `127.0.1.1` line for the host) | `getent hosts $(hostname -f)` | [ ] |
| 4 | A record resolves to the server IP | `dig +short A mail.example.com` | [ ] |
| 5 | MX record points to the FQDN | `dig +short MX example.com` | [ ] |
| 6 | PTR (reverse DNS) matches the FQDN | `dig +short -x <IP>` | [ ] |
| 7 | Time sync running | `timedatectl` | [ ] |
| 8 | Resolver works and is fast | `dig example.com @<resolver>` | [ ] |
| 9 | Required ports reachable from outside | `./scripts/mail-diag.sh example.com` (from another host) | [ ] |
| 10 | Outbound port 25 not blocked by upstream | `timeout 5 bash -c '</dev/tcp/<remote-mx>/25' && echo open` | [ ] |
| 11 | Firewall rules set | `sudo ufw status verbose` | [ ] |
| 12 | AppArmor mode known | `sudo aa-status` | [ ] |
| 13 | Separate volume for mail store, free space checked | `lsblk`, `df -h` | [ ] |
| 14 | RAM / CPU meet vendor minimums | `free -h`, `nproc` | [ ] |
| 15 | Backup target decided | `ls -ld <backup-path>` | [ ] |
| 16 | Locale is `en_US.UTF-8` (Zimbra, Carbonio) | `locale \| grep LANG` | [ ] |

## Common commands

```bash
# Update
sudo apt update && sudo apt -y full-upgrade

# Hostname
sudo hostnamectl set-hostname mail.example.com

# Static IP: edit /etc/netplan/<file>.yaml, then
sudo netplan try

# Firewall
sudo ufw allow OpenSSH
sudo ufw allow 25,465,587,110,143,993,995,80,443/tcp
sudo ufw enable

# Locale
sudo locale-gen en_US.UTF-8 && sudo update-locale LANG=en_US.UTF-8
```

## Lab records

| Server | OS | Date | Record |
|---|---|---|---|
| mail02 | Ubuntu 22.04.5 | 2026-12-12 | [`lab-record-mail02.md`](lab-record-mail02.md) |
