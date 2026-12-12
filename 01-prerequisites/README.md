# Pre-deployment Checklist

## Objective
Confirm everything a mail platform needs **before** installing it.

The checklist is split by OS, because the commands differ (firewall, MAC, time sync, packages):

| OS | Checklist | Lab records |
|---|---|---|
| Ubuntu | [`ubuntu/README.md`](ubuntu/README.md) | [`ubuntu/lab-record-mail02.md`](ubuntu/lab-record-mail02.md) (Ubuntu 22.04.5) |
| RHEL | [`rhel/README.md`](rhel/README.md) | Not built yet |

Both checklists cover the same 16 items, in the same order, so results can be compared side by side.

## What differs between the two

| Item | Ubuntu | RHEL |
|---|---|---|
| Package manager | `apt` | `dnf` (needs `subscription-manager register` first) |
| Static IP | netplan (`/etc/netplan/*.yaml`) | NetworkManager (`nmcli`) |
| Time sync | `systemd-timesyncd` (`timedatectl`) | `chronyd` (`chronyc tracking`) |
| Firewall | `ufw` | `firewalld` (`firewall-cmd`) |
| Mandatory access control | AppArmor (`aa-status`) | SELinux (`getenforce`) |
| `/etc/hosts` gotcha | Installer adds `127.0.1.1 <hostname>`; remove it | No such line by default |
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
> **Fill in** after each deployment.
