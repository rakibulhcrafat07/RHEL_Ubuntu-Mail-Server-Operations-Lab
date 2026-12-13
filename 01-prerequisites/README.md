# Pre-deployment Checklist

## Objective
Confirm everything a mail platform needs **before** installing it.

The checklist is split by OS, because the commands differ (firewall, MAC, time sync, packages):

| OS | Checklist | Status |
|---|---|---|
| Ubuntu | [`ubuntu/README.md`](ubuntu/README.md) | mail02, Ubuntu 22.04.5: complete (15 of 16, item 13 skipped by choice) |
| RHEL | [`rhel/README.md`](rhel/README.md) | mail01, RHEL 9.9: complete (15 of 16, item 13 skipped by choice) |

Both checklists cover the same 16 items, in the same order, so results can be compared side by side.

## Results side by side

| # | Item | Ubuntu (mail02) | RHEL (mail01) |
|---|---|---|---|
| 1 | OS supported | ✅ 22.04.5 | ✅ 9.9 |
| 2 | FQDN | ✅ `mail02.lab.example.com` | ✅ `mail01.lab.example.com` |
| 3 | `/etc/hosts` | ✅ | ✅ |
| 4 | A record | ✅ `192.168.1.159` | ✅ `192.168.1.126` |
| 5 | MX record | ✅ priority 10 | ✅ priority 10 |
| 6 | PTR record | ✅ | ✅ |
| 7 | Time sync | ✅ | ✅ |
| 8 | Resolver | ✅ dnsmasq | ✅ dnsmasq |
| 9 | Network path from outside (Kali) | ✅ ping OK, 22 open, 25 reachable | ✅ ping OK, 22 open, 25 reachable |
| 10 | Outbound 25 | ✅ open | ✅ open |
| 11 | Firewall | ✅ ufw | ✅ firewalld |
| 12 | MAC security | ✅ AppArmor enforce | ✅ SELinux Enforcing |
| 13 | Separate mail volume | ⚠️ no (lab) | ⚠️ no (lab) |
| 14 | RAM / CPU | ✅ 8 GB / 4 | ✅ 8 GB / 4 |
| 15 | Backup target | ✅ `/backup` | ✅ `/backup` |
| 16 | Locale | ✅ `en_US.UTF-8` | ✅ `en_US.UTF-8` |

Open mail ports and the SMTP banner can only be checked once mail software runs: that check lives in each platform's post-install checklist in `02-deployment/`.

## What differs between the two

| Item | Ubuntu | RHEL |
|---|---|---|
| Package manager | `apt` | `dnf` (needs `subscription-manager register` first) |
| Static IP | netplan (`/etc/netplan/*.yaml`) | NetworkManager (`nmcli`) |
| Time sync | `systemd-timesyncd` (`timedatectl`) | `chronyd` (`chronyc tracking`) |
| Firewall | `ufw` | `firewalld` (`firewall-cmd`) |
| Mandatory access control | AppArmor (`aa-status`) | SELinux (`getenforce`) |
| `/etc/hosts` gotcha | Installer adds `127.0.1.1 <hostname>`; remove it | No such line by default |
| Registration | Not needed | Required before `dnf` works |
| Default disk layout | `/` gets half the disk (extend with `lvextend`) | Separate `/home`; XFS cannot shrink |
| Port 53 for dnsmasq | Clash with systemd-resolved: use `bind-interfaces` | Free |
| Local DNS stub | `systemd-resolved` on `127.0.0.53` | None by default |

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
- Check `/etc/hosts` right after setting the host name; both OSes needed a fix (Ubuntu `127.0.1.1`, RHEL installer typo).
- When ping by name fails, ping by IP first: if the IP works, the problem is DNS.
- Take a snapshot **after** the last prerequisite step. Ubuntu's `01-base-clean` was taken before dnsmasq, so a restore needs Steps 7 to 9 again.
