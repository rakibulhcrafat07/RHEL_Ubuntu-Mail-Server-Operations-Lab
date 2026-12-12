# Prerequisites Lab Record: mail02 (Ubuntu 22.04)

| Field | Value |
|---|---|
| Date | 2026-12-12 |
| Server | `mail02.lab.example.com` |
| Category | Deployment (pre-install) |
| Environment | Home lab, VirtualBox |
| Platform to install | Not chosen yet (Zimbra / Carbonio / Stalwart) |

## Environment

| Item | Value |
|---|---|
| Host | Windows desktop, Ryzen 7 7800X3D (8c/16t), ~28 GB RAM, VirtualBox |
| VM name | `mail02-ubuntu` |
| OS | Ubuntu 22.04.5 LTS Server, kernel 5.15.0-208 |
| vCPU / RAM / disk | 4 / 8 GB / 80 GB (LVM, `/` extended to 77 GB) |
| Network | VirtualBox bridged adapter |
| IP | `192.168.1.159/24`, gateway `192.168.1.1` (static, netplan) |
| Admin user | `rafat` (sudo) |
| DNS | No public domain. `dnsmasq` on the VM is the lab DNS for `lab.example.com` |

## Steps done

### Hostname and /etc/hosts
```bash
sudo hostnamectl set-hostname mail02.lab.example.com
# /etc/hosts maps 192.168.1.159 to mail02.lab.example.com mail02
```

### Static IP (netplan)
- File: `/etc/netplan/01-static.yaml` (address `192.168.1.159/24`, gateway `192.168.1.1`).
- cloud-init network config disabled so it does not overwrite netplan.
- After dnsmasq was set up, the netplan nameserver was changed to the local resolver:
```bash
sudo sed -i 's/addresses: \[1.1.1.1, 8.8.8.8\]/addresses: [127.0.0.1]/' /etc/netplan/01-static.yaml
sudo netplan apply
```

### Time
- Time zone `Asia/Dhaka`, NTP synchronized (`timedatectl`).

### Firewall (ufw)
- Active. Allowed: `OpenSSH`, `25, 465, 587, 110, 143, 993, 995, 80, 443`.

### Lab DNS (dnsmasq)
Records in `/etc/dnsmasq.d/lab.conf`:
- A: `mail02.lab.example.com → 192.168.1.159`
- MX: `lab.example.com → mail02.lab.example.com` (priority 10)
- PTR and `no-hosts` (added in this step):
```bash
echo "ptr-record=159.1.168.192.in-addr.arpa,mail02.lab.example.com" | sudo tee -a /etc/dnsmasq.d/lab.conf
echo "no-hosts" | sudo tee -a /etc/dnsmasq.d/lab.conf
sudo systemctl restart dnsmasq
```

### Backup target
```bash
sudo mkdir -p /backup && sudo chmod 700 /backup
```

## Verification (real output)

```text
$ host -t MX lab.example.com
lab.example.com mail is handled by 10 mail02.lab.example.com.

$ host mail02.lab.example.com
mail02.lab.example.com has address 192.168.1.159

$ ping -c 2 google.com
2 packets transmitted, 2 received, 0% packet loss

$ dig +short -x 192.168.1.159 @127.0.0.1
mail02.lab.example.com.

$ sudo aa-status | head -3
apparmor module is loaded.
38 profiles are loaded.
38 profiles are in enforce mode.

$ locale | grep LANG
LANG=en_US.UTF-8

$ ls -ld /backup
drwx------ 2 root root 4096 Dec 13 01:14 /backup
```

Outbound port 25 to a Gmail MX: open.

## Checklist result

| # | Item | Result |
|---|---|---|
| 1 | OS supported | ✅ Ubuntu 22.04 (supported by Zimbra, Carbonio, Stalwart) |
| 2 | Hostname is FQDN | ✅ `mail02.lab.example.com` |
| 3 | `/etc/hosts` entry | ✅ |
| 4 | A record | ✅ lab DNS (dnsmasq) |
| 5 | MX record | ✅ lab DNS (dnsmasq), priority 10 |
| 6 | PTR record | ✅ lab DNS (dnsmasq) |
| 7 | Time sync | ✅ Asia/Dhaka, NTP synced |
| 8 | Resolver | ✅ `127.0.0.1` (dnsmasq) |
| 9 | Ports reachable from outside | ⏳ Deferred: check from Kali with `../../scripts/mail-diag.sh` after the platform is installed |
| 10 | Outbound port 25 | ✅ open |
| 11 | Firewall | ✅ ufw active |
| 12 | AppArmor mode | ✅ loaded, 38 profiles enforce |
| 13 | Separate mail-store volume | ⚠️ No. Lab decision: single `/` with ~66 GB free |
| 14 | RAM / CPU | ✅ 8 GB / 4 vCPU |
| 15 | Backup target | ✅ `/backup` (same disk; lab only) |
| 16 | Locale | ✅ `en_US.UTF-8` |

## Known issues / notes

| Issue | Note |
|---|---|
| `dig -x` without `@127.0.0.1` also returns `mail02.` | systemd-resolved stub answers from `/etc/hosts` too. Querying dnsmasq directly gives only the FQDN. |
| dnsmasq listens on port 53 | Zimbra and Carbonio can run their own DNS cache on port 53. Decide before install which one keeps the port. |
| `/backup` is on the same virtual disk | Fine for practice. A real backup must be on another disk or host (see `../../07-backup-restore/`). |

## Snapshot
- VirtualBox snapshot `01-base-clean` taken after the base setup.

## Lessons learned
> **Fill in.**
