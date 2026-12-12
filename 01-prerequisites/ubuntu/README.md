# Pre-deployment Checklist: Ubuntu

Server: `mail02.lab.example.com`, Ubuntu 22.04.5 LTS, VirtualBox lab. Date: 2026-12-12 / 13 (Asia/Dhaka).

**Status: 14 of 16 done.** Item 9 (external port check) waits until a mail platform is installed. Item 13 (separate mail-store volume) skipped on purpose for the lab.

All screenshots are in [`screenshots/`](screenshots/).

## Checklist

| # | Item | Command | Result on mail02 | Evidence | Done |
|---|---|---|---|---|---|
| 1 | OS supported | `cat /etc/os-release` | Ubuntu 22.04.5 (supported by Zimbra, Carbonio, Stalwart) | [05](screenshots/05-first-login-console.png) | [x] |
| 2 | Hostname is FQDN | `hostname -f` | `mail02.lab.example.com` | [07](screenshots/07-hostname-timezone-route.png), [08](screenshots/08-login-after-reboot.png) | [x] |
| 3 | `/etc/hosts` entry | `getent hosts $(hostname -f)` | `192.168.1.159  mail02.lab.example.com  mail02` | [08](screenshots/08-login-after-reboot.png) | [x] |
| 4 | A record | `dig +short A <fqdn>` | lab DNS (dnsmasq) | [12](screenshots/12-resolver-mx-ping.png) | [x] |
| 5 | MX record | `dig +short MX <domain>` | lab DNS, priority 10 | [12](screenshots/12-resolver-mx-ping.png) | [x] |
| 6 | PTR record | `dig +short -x <IP> @127.0.0.1` | lab DNS | [15](screenshots/15-ptr-check-dnsmasq.png) | [x] |
| 7 | Time sync | `timedatectl` | Asia/Dhaka, NTP synced | [07](screenshots/07-hostname-timezone-route.png) | [x] |
| 8 | Resolver | `dig <name> @127.0.0.1` | `127.0.0.1` (dnsmasq) | [12](screenshots/12-resolver-mx-ping.png) | [x] |
| 9 | Ports reachable from outside | `../../scripts/mail-diag.sh <domain>` (from another host) | ⏳ After platform install, from Kali | | [ ] |
| 10 | Outbound port 25 | `timeout 5 bash -c 'echo > /dev/tcp/<remote-mx>/25'` | open | [09](screenshots/09-port25-check.png) | [x] |
| 11 | Firewall | `sudo ufw status numbered` | ufw active, mail ports allowed | [10](screenshots/10-ufw-rules.png) | [x] |
| 12 | AppArmor mode | `sudo aa-status` | loaded, 38 profiles enforce | [13](screenshots/13-ptr-apparmor-locale.png) | [x] |
| 13 | Separate mail-store volume | `lsblk`, `df -h` | ⚠️ No. Lab decision: single `/` (~77 GB) | [04](screenshots/04-install-storage-summary.png), [08](screenshots/08-login-after-reboot.png) | [ ] |
| 14 | RAM / CPU | `free -h`, `nproc` | 8 GB / 4 vCPU | [01](screenshots/01-vm-hardware.png) | [x] |
| 15 | Backup target | `ls -ld /backup` | `/backup` (same disk; lab only) | [14](screenshots/14-no-hosts-backup.png) | [x] |
| 16 | Locale | `locale \| grep LANG` | `en_US.UTF-8` | [13](screenshots/13-ptr-apparmor-locale.png) | [x] |

## Environment

| Item | Value |
|---|---|
| Host | Windows desktop, Ryzen 7 7800X3D (8c/16t), ~28 GB RAM, VirtualBox |
| VM name | `mail02-ubuntu` |
| OS | Ubuntu 22.04.5 LTS Server, kernel 5.15.0-208-generic |
| vCPU / RAM / disk | 4 / 8 GB / 80 GB |
| Disk layout | `/boot` 2 GB ext4, LVM `ubuntu-vg` → `ubuntu-lv` mounted at `/` (ext4), extended to use the whole VG (~77 GB) |
| Network | VirtualBox bridged adapter (Realtek 2.5GbE) |
| IP | `192.168.1.159/24`, gateway `192.168.1.1` (static, netplan) |
| Admin user | `rafat` (sudo) |
| DNS | No public domain. `dnsmasq` on the VM is the lab DNS for `lab.example.com` |

## Step 1: Create the VM

VirtualBox → New: 8192 MB RAM, 4 CPUs, 80 GB disk. Network adapter set to **Bridged** so the VM gets its own LAN address and Kali/Windows can reach it.

![VM hardware: 8192 MB, 4 CPU](screenshots/01-vm-hardware.png)

![Network: Bridged Adapter](screenshots/02-vm-network-bridged.png)

## Step 2: Install Ubuntu (storage)

Guided storage: use entire 80 GB disk, **set up as LVM group**, no LUKS. The installer only gives `/` about 39 GB and leaves ~39 GB free in the VG, so `/` was extended after install.

![Guided storage with LVM](screenshots/03-install-guided-storage-lvm.png)

![Storage summary: / 38.996G, 39G free in ubuntu-vg](screenshots/04-install-storage-summary.png)

## Step 3: First login (console and SSH)

Ubuntu 22.04.5, kernel 5.15.0-208, IP `192.168.1.159` on `enp0s3`. `/` shows 38.09 GB before the extend.

![First console login](screenshots/05-first-login-console.png)

![First SSH login](screenshots/06-first-ssh-login.png)

## Step 4: Hostname, time zone, cleanup

```bash
sudo hostnamectl set-hostname mail02.lab.example.com
sudo timedatectl set-timezone Asia/Dhaka
sudo apt autoremove -y
hostname -f
timedatectl
ip route
```

`sudo: unable to resolve host mail02.lab.example.com` and `hostname: No address associated with hostname` appear here because `/etc/hosts` did not have the new name yet. Fixed by adding `192.168.1.159  mail02.lab.example.com  mail02` to `/etc/hosts`. `timedatectl` shows `Asia/Dhaka (+06)`, **System clock synchronized: yes**, NTP active. The route was still DHCP at this point.

![Hostname, timedatectl, ip route](screenshots/07-hostname-timezone-route.png)

## Step 5: Static IP, upgrade, extend `/`, reboot

- Static IP in `/etc/netplan/01-static.yaml` (`192.168.1.159/24`, gateway `192.168.1.1`); cloud-init network config disabled so it does not overwrite netplan.
- Full upgrade; LV extended so `/` uses the whole VG.

After reboot: login banner shows the FQDN, `/` is **76.47 GB**, **0 updates** pending, same IP.

![Login after reboot: FQDN, 76.47GB, 0 updates](screenshots/08-login-after-reboot.png)

## Step 6: Outbound port 25 and firewall

```bash
sudo ufw status
sudo ss -tlnp
timeout 5 bash -c 'echo > /dev/tcp/gmail-smtp-in.l.google.com/25' && echo "PORT 25 OPEN" || echo "PORT 25 BLOCKED"
```

Result: `PORT 25 OPEN`. Before the firewall, only `systemd-resolved` (127.0.0.53:53) and `sshd` (22) were listening, so nothing conflicts with mail ports.

![Port 25 check](screenshots/09-port25-check.png)

```bash
sudo ufw allow OpenSSH
sudo ufw allow 25,465,587/tcp
sudo ufw allow 143,993,110,995/tcp
sudo ufw allow 80,443/tcp
sudo ufw --force enable
sudo ufw status numbered
```

![ufw active with mail ports](screenshots/10-ufw-rules.png)

## Step 7: Lab DNS with dnsmasq (A, MX)

```bash
sudo apt install -y dnsmasq
sudo tee /etc/dnsmasq.d/lab.conf > /dev/null <<'EOF'
listen-address=127.0.0.1,192.168.1.159
bind-interfaces
server=1.1.1.1
server=8.8.8.8
domain=lab.example.com
address=/mail02.lab.example.com/192.168.1.159
mx-host=lab.example.com,mail02.lab.example.com,10
EOF
sudo systemctl restart dnsmasq
sudo systemctl enable dnsmasq
dig +short @127.0.0.1 mail02.lab.example.com
dig +short @127.0.0.1 MX lab.example.com
dig +short @127.0.0.1 google.com
```

The first automatic start during `apt install` **failed**: `failed to create listening socket for port 53: Address already in use`, because `systemd-resolved` holds `127.0.0.53:53`. The `listen-address` + `bind-interfaces` lines make dnsmasq bind only to `127.0.0.1` and `192.168.1.159`, so the restart succeeded. The `dig` answers prove it: `192.168.1.159`, `10 mail02.lab.example.com.`, and Google addresses.

![dnsmasq install, first start fails, dig works after config](screenshots/11-dnsmasq-install.png)

Point the system resolver to dnsmasq and test:

```bash
sudo sed -i 's/addresses: \[1.1.1.1, 8.8.8.8\]/addresses: [127.0.0.1]/' /etc/netplan/01-static.yaml
sudo netplan apply
systemctl is-active dnsmasq
host -t MX lab.example.com
host mail02.lab.example.com
ping -c 2 google.com
```

Result: `active`, `lab.example.com mail is handled by 10 mail02.lab.example.com.`, `mail02.lab.example.com has address 192.168.1.159`, ping 0% loss (~48 ms).

![Resolver to 127.0.0.1, MX/A/ping OK](screenshots/12-resolver-mx-ping.png)

## Step 8: PTR, AppArmor, locale

```bash
echo "ptr-record=159.1.168.192.in-addr.arpa,mail02.lab.example.com" | sudo tee -a /etc/dnsmasq.d/lab.conf
sudo systemctl restart dnsmasq
dig +short -x 192.168.1.159
sudo aa-status | head -3
locale | grep LANG
```

Result: PTR returns `mail02.lab.example.com.` (plus `mail02.` from `/etc/hosts`), AppArmor loaded with 38 profiles in enforce mode, `LANG=en_US.UTF-8`.

![PTR, AppArmor, locale](screenshots/13-ptr-apparmor-locale.png)

## Step 9: `no-hosts` and backup folder

`no-hosts` stops dnsmasq from also serving `/etc/hosts`.

```bash
sudo mkdir -p /backup && sudo chmod 700 /backup
echo "no-hosts" | sudo tee -a /etc/dnsmasq.d/lab.conf
sudo systemctl restart dnsmasq
dig +short -x 192.168.1.159
dig +short mail02.lab.example.com
ls -ld /backup
```

![no-hosts and /backup](screenshots/14-no-hosts-backup.png)

The extra `mail02.` answer still appears through the default resolver path because `systemd-resolved` also answers from `/etc/hosts`. Asking dnsmasq directly gives only the FQDN:

```bash
dig +short -x 192.168.1.159 @127.0.0.1
# mail02.lab.example.com.
```

![PTR asked directly to dnsmasq](screenshots/15-ptr-check-dnsmasq.png)

## Step 10: Snapshot

VirtualBox snapshot **`01-base-clean`** taken at 2026-12-13 00:59 (+06), after the base OS setup and firewall, **before** dnsmasq (Step 7 onward). Take a new snapshot (for example `02-prereq-done`) before installing a platform.

![Snapshot 01-base-clean](screenshots/16-virtualbox-snapshot.png)

## Known issues / notes
| Issue | Cause | Fix / note |
|---|---|---|
| `sudo: unable to resolve host` after renaming | New hostname not in `/etc/hosts` | Add `IP FQDN short` to `/etc/hosts` |
| dnsmasq fails: port 53 already in use | `systemd-resolved` stub on `127.0.0.53:53` | `listen-address=127.0.0.1,<IP>` + `bind-interfaces` |
| `dig -x` without `@127.0.0.1` also returns `mail02.` | systemd-resolved also answers from `/etc/hosts` | Query dnsmasq directly to check the real PTR |
| Ubuntu installer gives `/` only half the disk | Default guided LVM layout | Extend the LV after install, or size it in the installer |
| dnsmasq listens on port 53 | | Zimbra and Carbonio can run their own DNS cache on port 53. Decide before install which one keeps the port. |
| `/backup` is on the same virtual disk | | Practice only. A real backup must be on another disk or host (see `../../07-backup-restore/`). |

## Lessons learned
> **Fill in.**
