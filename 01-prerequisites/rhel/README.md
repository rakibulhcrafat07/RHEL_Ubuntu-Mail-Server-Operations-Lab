# Pre-deployment Checklist: RHEL

Server: `mail01.lab.example.com`, Red Hat Enterprise Linux 9.9 (Plow), VirtualBox lab. Date: 2026-12-13 (Asia/Dhaka).

**Status: complete.** 15 of 16 done; item 13 (separate mail-store volume) skipped on purpose for the lab.

All screenshots are in [`screenshots/`](screenshots/). Personal details (account name, Windows user name, MAC address, machine ID) are greyed out, following [`SANITIZATION.md`](../../SANITIZATION.md).

## Checklist

| # | Item | Command | Result on mail01 | Evidence | Done |
|---|---|---|---|---|---|
| 1 | OS supported | `cat /etc/redhat-release` | RHEL 9.9 (supported by Zimbra, Carbonio, Stalwart) | [12](screenshots/12-ssh-hostname-disk-subscription.png) | ✅ |
| 2 | Hostname is FQDN | `hostname -f` | `mail01.lab.example.com` | [12](screenshots/12-ssh-hostname-disk-subscription.png), [13](screenshots/13-hosts-time-dnf-update.png) | ✅ |
| 3 | `/etc/hosts` entry | `getent hosts $(hostname -f)` | `192.168.1.126 mail01.lab.example.com mail01` | [13](screenshots/13-hosts-time-dnf-update.png) | ✅ |
| 4 | A record | `dig +short mail01.lab.example.com` | `192.168.1.126` (lab DNS, dnsmasq) | [16](screenshots/16-dnsmasq-dns-backup.png) | ✅ |
| 5 | MX record | `dig +short MX lab.example.com` | `10 mail01.lab.example.com.` | [16](screenshots/16-dnsmasq-dns-backup.png) | ✅ |
| 6 | PTR record | `dig +short -x 192.168.1.126` | `mail01.lab.example.com.` | [16](screenshots/16-dnsmasq-dns-backup.png) | ✅ |
| 7 | Time sync | `timedatectl` | Asia/Dhaka, synchronized: yes | [13](screenshots/13-hosts-time-dnf-update.png) | ✅ |
| 8 | Resolver | `nmcli con mod enp0s3 ipv4.dns 127.0.0.1` | `127.0.0.1` (dnsmasq), google.com resolves | [16](screenshots/16-dnsmasq-dns-backup.png) | ✅ |
| 9 | Network path and firewall from outside | `ping`, `nc -vz 192.168.1.126 22/25` from Kali (Step 11) | ping OK, 22 `open`, 25 `Connection refused` = reachable, firewall allows. Open mail ports + SMTP banner are checked in `02-deployment/` | [19](screenshots/19-kali-reachability.png) | ✅ |
| 10 | Outbound port 25 | `timeout 5 bash -c 'echo > /dev/tcp/<remote-mx>/25'` | `PORT 25 OPEN` | [15](screenshots/15-firewall-port25-selinux-locale.png) | ✅ |
| 11 | Firewall | `sudo firewall-cmd --list-services` | firewalld running, mail services allowed | [15](screenshots/15-firewall-port25-selinux-locale.png) | ✅ |
| 12 | SELinux mode | `getenforce` | `Enforcing` | [15](screenshots/15-firewall-port25-selinux-locale.png) | ✅ |
| 13 | Separate mail-store volume | `lsblk`, `df -h` | No. Lab decision: mail data on `/` (48 GB, 46 GB free) | [12](screenshots/12-ssh-hostname-disk-subscription.png) | ⚠️ |
| 14 | RAM / CPU | VirtualBox settings | 8 GB / 4 vCPU | [01](screenshots/01-vm-summary.png) | ✅ |
| 15 | Backup target | `ls -ld /backup` | `/backup` (same disk; lab only) | [16](screenshots/16-dnsmasq-dns-backup.png) | ✅ |
| 16 | Locale | `locale \| grep LANG` | `en_US.UTF-8` | [15](screenshots/15-firewall-port25-selinux-locale.png) | ✅ |

## The big picture: how one email travels (simple example)

Every step in this file prepares one piece of this journey. Imagine `user1@lab.example.com` sends a mail to `friend@gmail.com`:

| # | What happens | Everyday example | Prepared in |
|---|---|---|---|
| 1 | The mail program connects to **our server** on port 587 and logs in. | You walk to the post office counter and show your ID. | Step 8 (ports, firewall) |
| 2 | Our server asks **DNS**: "Where does gmail.com take its mail?" DNS answers with Gmail's **MX** record. | You look up the company's mailroom address in a phone book. | Step 9 (DNS, MX) |
| 3 | Our server opens a connection to Gmail on **port 25** and says "Hello, I am `mail01.lab.example.com`". | The postman drives to the other company's gate and introduces himself by full name. | Step 5 (FQDN), Step 8 (outbound 25) |
| 4 | Gmail checks the **PTR** record of our IP: does this IP really belong to `mail01.lab.example.com`? | The guard checks the caller ID: does the name match the number? | Step 9 (PTR) |
| 5 | Gmail checks the time on our signatures and certificates. | A cheque with a wrong date is refused. | Step 6 (time sync) |
| 6 | Gmail accepts the mail. | The parcel is delivered. | |

If any piece is missing, the mail is late, lands in spam, or is refused. That is why we check all of them **before** installing the mail software.

## Environment

| Item | Value |
|---|---|
| Host | Windows desktop, Ryzen 7 7800X3D (8c/16t), ~28 GB RAM, VirtualBox |
| VM name | `mail01-rhel9` |
| ISO | `rhel-9.9-x86_64-dvd.iso` (free Red Hat Developer subscription) |
| OS | RHEL 9.9 (Plow), kernel `5.14.0-741.35.1.el9_9.x86_64` |
| vCPU / RAM / disk | 4 / 8 GB / 80 GB (dynamically allocated) |
| Disk layout | `/boot` 1 GB, LVM `rhel`: `/` 47.8 GB (xfs), `/home` 23.3 GB, swap 7.9 GB |
| Network | VirtualBox bridged adapter (Realtek 2.5GbE), interface `enp0s3` |
| IP | `192.168.1.126/24`, gateway `192.168.1.1` (static, NetworkManager) |
| Subscription | Registered, Simple Content Access, Red Hat Insights connected |
| Admin user | `rafat` (administrator / wheel). Root password set; root SSH login not allowed |
| DNS | No public domain. `dnsmasq` on the VM is the lab DNS for `lab.example.com` |

---

## Step 1: Create the VM

> **In simple words (example):** A **VM** (virtual machine) is a computer inside your computer. Think of your PC as a big house and the VM as one rented room: it gets its own share of RAM, CPU and disk, and whatever breaks inside the room does not break the house.
>
> **Bridged** network means the room gets its **own door to the street**: the home router sees the VM as a separate device with its own IP, like a new phone joining your Wi-Fi.

VirtualBox → New: name `mail01-rhel9`, ISO `rhel-9.9-x86_64-dvd.iso`, type Red Hat (64-bit), **Skip Unattended Install** (so we choose every option ourselves), 8192 MB RAM, 4 CPUs, 80 GB disk, not pre-allocated (the file grows as it fills).

![VM summary](screenshots/01-vm-summary.png)

Settings → Network → Adapter 1 → **Bridged Adapter** on the Realtek card.

![Bridged adapter](screenshots/02-vm-network-bridged.png)

---

## Step 2: Installer: connect to Red Hat

> **In simple words (example):** RHEL is free for developers, but Red Hat wants to know **who** is using it, like a library card. **Registering** = showing your library card. Without it the library (Red Hat's package servers, the **CDN**) will not lend you any books (packages), and `dnf install` fails.

### Basic terms

| Term | What it means | Why it matters |
|---|---|---|
| **Subscription** | Your right to get RHEL updates and packages. The Developer subscription is free. | Without it, no `dnf install` and no security updates. |
| **CDN** (Content Delivery Network) | Red Hat's download servers. | After registering, the installer downloads packages from here (shown as "Installation Source: Red Hat CDN"). |
| **Simple Content Access (SCA)** | Registering is enough to get all content; no need to attach a subscription to each machine. | One step less. `subscription-manager status` shows it. |
| **Red Hat Insights** | A free Red Hat service that scans the system and reports known problems and security risks. | Useful extra check; you can view it on console.redhat.com. |
| **Activation key** | Another way to register without typing a password. | Used for automation; we used the account method. |

What was done: Authentication **Account**, entered the Red Hat account, **Connect to Red Hat Insights** ticked, **Register**.

![Connect to Red Hat](screenshots/03-connect-to-redhat.png)

Result: **The system is registered**, **Connected to Red Hat Insights**, **Subscribed in Simple Content Access mode**.

![Registered, SCA](screenshots/04-registered-sca.png)

---

## Step 3: Installer: network, software, kdump, users

### 3.1 Network & host name

> **In simple words (example):** This screen is the VM's **ID card**: its address (IP), its gate (default route), its phone book (DNS), and its name (host name).

The network card was switched **on** and got an address from the router by DHCP:

| Field | Value | Meaning |
|---|---|---|
| IP Address | `192.168.1.126/24` | The VM's address on the home network. |
| Default Route | `192.168.1.1` | The gate (router) to the internet. |
| DNS | `192.168.1.1` | The router also answers DNS for now. |
| Current host name | `localhost` | Not set yet. |

![Network & host name](screenshots/05-network-hostname.png)

> **Known issue (real):** the host name typed here ended up as `mail.lab.example.com` (typo, missing `01`). It was fixed after install in Step 5.

### 3.2 Installation summary (before)

Items with a ⚠️ must be finished first: Root Password (disabled), User Creation (no user), and Software Selection (waits until the installation source is ready; after registering it becomes **Red Hat CDN**).

![Installation summary before](screenshots/06-install-summary-before.png)

### 3.3 Software selection: Server

> **In simple words (example):** Choosing a base environment is like choosing a furnished or empty flat. **Server** = basic furniture, no TV (no desktop). We do **not** tick **Mail Server**, because that would bring Postfix and Dovecot, and Zimbra/Carbonio bring their own. It would be like moving into a flat that already has someone else's furniture in the rooms you need.

| Choice | Why |
|---|---|
| **Server** (no GUI) | A mail server needs no desktop. Saves RAM and has fewer packages to patch. |
| No additional software | Everything else is installed later, on purpose. |
| **Mail Server** group **not** ticked | Avoids a pre-installed Postfix that would fight the platform's own MTA for port 25. |

![Software selection: Server](screenshots/07-software-selection-server.png)

### 3.4 KDUMP: disabled

> **In simple words (example):** **kdump** is a **black box flight recorder** for the kernel: if the system crashes, it saves a memory dump for later analysis. But it **reserves RAM all the time**, even when nothing crashes. In a small lab, RAM is more useful to the mail server.

The screen first showed **Enable kdump** ticked with automatic memory reservation. It was unticked.

![KDUMP screen](screenshots/08-kdump.png)

### 3.5 Root password and admin user

| Item | Value | Why |
|---|---|---|
| Root password | Set | Needed for rescue mode. |
| Root SSH login | **Not allowed** | Attackers always try `root` first. Log in as a normal user and use `sudo`. |
| User | `rafat`, **administrator** | Added to the `wheel` group, so `sudo` works. |

### 3.6 Ready and installed

Summary ready: Connect to Red Hat **Registered**, Installation Source **Red Hat CDN**, Software **Server**, Installation Destination **Automatic partitioning**, KDUMP **disabled**, Network **Connected: enp0s3**, Root **password is set**, **Administrator rafat will be created**.

![Installation summary ready](screenshots/09-install-summary-ready.png)

**Complete!** → **Reboot System**.

![Installation complete](screenshots/10-install-complete.png)

---

## Step 4: First login (console)

> **In simple words (example):**
> - **Console** = sitting **at the computer** with its own keyboard and screen.
> - **SSH** = controlling the computer **from another room by phone**, on a secure line. We use SSH from Step 5.

### How to read the login screen (real)
- `Red Hat Enterprise Linux 9.9 (Plow)`: version 9.9; "Plow" is the code name of RHEL 9.
- `Kernel 5.14.0-741.35.1.el9_9.x86_64 on an x86_64`: kernel version; `el9_9` = built for Enterprise Linux 9.9.
- `Activate the web console with: systemctl enable --now cockpit.socket`: **Cockpit** is a web admin page (port 9090). Not needed; we leave it off.
- `mail login:` and `[rafat@mail ~]$`: the host name is `mail`, the typo from Step 3.1.

![First console login](screenshots/11-first-console-login.png)

---

## Step 5: SSH in, fix the host name, check OS, disk and subscription

### Basic terms

| Term | What it means | Why it matters for a mail server |
|---|---|---|
| **SSH fingerprint** | A unique ID of the server's key. First connection asks `yes/no`, then remembers it. | Like saving a new contact: next time SSH warns you if someone pretends to be this server. |
| **FQDN** | Host + domain: `mail01.lab.example.com`. | Mail servers introduce themselves with it. Zimbra and Carbonio refuse to install without a real FQDN. |
| **`sudo` lecture** | The "Respect the privacy of others..." text shown the first time a user runs `sudo`. | Normal. Appears once. |
| **LVM** on RHEL | Volume group `rhel` with LVs `root`, `swap`, `home`. | Same idea as Ubuntu: cupboards with movable shelves. |
| **XFS** | RHEL's default filesystem. It can **grow** but can **not shrink**. | You cannot take space back from `/home` later. Plan sizes first. |

> **In simple words (example):** `hostnamectl set-hostname` is like correcting a spelling mistake on your **name plate**. The shell prompt (`[rafat@mail ~]`) still shows the old name until you open a new session, like a visitor's badge printed before the correction.

### Commands

```bash
ssh rafat@192.168.1.126                                 # from Windows (cmd / PowerShell)
sudo hostnamectl set-hostname mail01.lab.example.com    # fix the typo from the installer
cat /etc/redhat-release                                 # exact RHEL version
hostnamectl                                             # host name and system details
ip -br a                                                # interfaces and IPs, brief
lsblk                                                   # disks, partitions, LVM volumes
df -h                                                   # free space per filesystem
sudo subscription-manager status                        # is the system registered?
```

### What the output showed (real)
- `Red Hat Enterprise Linux release 9.9 (Plow)`.
- `Static hostname: mail01.lab.example.com`: the typo is fixed. `Virtualization: oracle` (VirtualBox), `Kernel: Linux 5.14.0-741.35.1.el9_9.x86_64`.
- `enp0s3 UP 192.168.1.126/24`.
- `lsblk`: `sda` 80G → `sda1` 1G `/boot`, `sda2` 79G LVM → `rhel-root` 47.8G `/`, `rhel-swap` 7.9G, `rhel-home` 23.3G `/home`.
- `df -h`: `/dev/mapper/rhel-root 48G, 2.7G used, 46G free` → mail data will live on `/`.
- `Overall Status: Registered` and `Content Access Mode is set to Simple Content Access`.

![SSH, hostname, disk, subscription](screenshots/12-ssh-hostname-disk-subscription.png)

> **Lab decision (disk):** automatic partitioning gave `/home` 23 GB. Because XFS cannot shrink, we kept it. Zimbra uses `/opt/zimbra` and Carbonio `/opt/zextras`, both on `/` with 46 GB free, which is enough for the lab.

---

## Step 6: `/etc/hosts`, time, updates

### Basic terms

| Term | What it means | Why it matters |
|---|---|---|
| **`/etc/hosts`** | A small local file that maps names to IPs, read before DNS. | The server must find its own FQDN even if DNS is down. |
| **NTP / chronyd** | Keeps the clock correct. RHEL uses **chronyd**. | TLS, DKIM and logins break if the clock is wrong. |
| **dnf** | RHEL's package manager (like `apt` on Ubuntu). | Installs and updates software. |
| **Repository** | A package store. RHEL uses **BaseOS** (core OS) and **AppStream** (apps, tools). | Both come from the Red Hat CDN after registering. |

> **In simple words (example):**
> - `/etc/hosts` = a note on your own fridge: "my name = this address".
> - NTP = setting your watch by the official TV clock every day.
> - `dnf update` with **Nothing to do** = you just bought a new phone and there are no app updates yet, because it was installed straight from the CDN with the latest packages.

### Commands

```bash
sudo sed -i '/mail01/d' /etc/hosts                                           # delete any old line containing mail01
echo "192.168.1.126 mail01.lab.example.com mail01" | sudo tee -a /etc/hosts  # add: IP  FQDN  short name
hostname -f
timedatectl | grep -E "Time zone|synchronized"                               # show only these two lines
sudo dnf -y update
```

| Part | Meaning |
|---|---|
| `sed -i '/PATTERN/d' FILE` | Delete lines that match, in place. Safe to re-run: no duplicate lines. |
| `tee -a` | Append to the file as root. |
| `grep -E "A\|B"` | Show lines that contain A **or** B. |

### What the output showed (real)
- `192.168.1.126 mail01.lab.example.com mail01` (the line written) and `mail01.lab.example.com` (`hostname -f` works).
- `Time zone: Asia/Dhaka (+06, +0600)` and `System clock synchronized: yes`.
- `Updating Subscription Management repositories.` → `AppStream (RPMs)` and `BaseOS (RPMs)` metadata downloaded → `Nothing to do. Complete!`.

![hosts, time, dnf update](screenshots/13-hosts-time-dnf-update.png)

---

## Step 7: Static IP with nmcli

### Basic terms

| Term | What it means | Why it matters |
|---|---|---|
| **DHCP** | The router hands out IPs automatically. The IP can change. | A mail server whose IP changes breaks DNS, firewall rules and clients. |
| **Static IP** | Set by hand, never changes. | Required for any server. |
| **NetworkManager / `nmcli`** | RHEL's network service and its command-line tool. (Ubuntu uses netplan.) | This is where the static IP lives on RHEL. |
| **Connection profile** | A saved set of network settings, here named `enp0s3`. | `nmcli con mod` edits it, `nmcli con up` applies it. |
| **`proto static`** | In `ip route`, means the route was set by hand, not by DHCP. | Proof the static IP is active. |

> **In simple words (example):** DHCP = staying in a hotel and getting **any free room**. Static IP = **owning a house**: the address never changes, so everyone can always find the mail server.

### Commands

```bash
nmcli con show                                       # list connection profiles
sudo nmcli con mod enp0s3 ipv4.method manual ipv4.addresses 192.168.1.126/24 \
     ipv4.gateway 192.168.1.1 ipv4.dns "1.1.1.1 8.8.8.8"
sudo nmcli con up enp0s3                             # re-activate with the new settings
ip -br a
ip route
ping -c 2 google.com
```

| Part | Meaning |
|---|---|
| `ipv4.method manual` | Stop using DHCP. |
| `ipv4.addresses 192.168.1.126/24` | The fixed IP (same one DHCP gave, so nothing else changes). |
| `ipv4.gateway 192.168.1.1` | The router. |
| `ipv4.dns "1.1.1.1 8.8.8.8"` | DNS servers for now (changed to `127.0.0.1` in Step 9). |

### What the output showed (real)
- `nmcli con show`: profile `enp0s3`, type `ethernet`, device `enp0s3`.
- `Connection successfully activated`.
- `enp0s3 UP 192.168.1.126/24`.
- `default via 192.168.1.1 dev enp0s3 proto static metric 100` → **static** now.
- `ping google.com`: `2 received, 0% packet loss`, about 50 ms.

![Static IP with nmcli](screenshots/14-static-ip-nmcli.png)

---

## Step 8: Firewall, outbound port 25, SELinux, listening ports, locale

### Basic terms

| Term | What it means | Why it matters |
|---|---|---|
| **Port** | A numbered door on an IP. Each service listens on its own port. | Mail uses several ports (table below). |
| **firewalld** | RHEL's firewall service; `firewall-cmd` is its tool. (Ubuntu uses ufw.) | Only needed ports should be open. |
| **Service** (firewalld) | A named set of ports, for example `smtp` = 25/tcp. | Easier than typing numbers. |
| **`--permanent` + `--reload`** | Save the rule to disk, then load saved rules. Without `--permanent`, a rule is lost on reboot. | Common RHCSA trap. |
| **SELinux** | RHEL's security layer: every file and process has a **label**, and rules decide which label may touch which. (Ubuntu uses AppArmor.) | If a mail service gets "permission denied" although file permissions look right, check SELinux. |
| **Enforcing** | SELinux really blocks what the rules do not allow. | Some platforms ask for permissive; decide per platform in `02-deployment/`. |
| **Locale** | Language and character set. | Zimbra and Carbonio expect `en_US.UTF-8`. |

> **In simple words (example):**
> - **IP** = building address, **port** = room number. Port 25 is the mail room, 443 the web reception, 22 the admin office.
> - **Firewall** = the security guard with a list of rooms visitors may enter.
> - **Outbound 25 blocked** = the local post office refuses to carry your letters out. Our test: **open**.
> - **SELinux** = every employee and every room has a **colour-coded badge**; a red badge only opens red doors, even if the door is unlocked.

### firewalld services used

| Service | Port(s) | Used for |
|---|---|---|
| `smtp` | 25 | Server-to-server mail |
| `smtps` | 465 | Clients send mail (implicit TLS) |
| `smtp-submission` | 587 | Clients send mail (STARTTLS) |
| `imap` / `imaps` | 143 / 993 | Clients read mail on the server |
| `pop3` / `pop3s` | 110 / 995 | Clients download mail |
| `http` / `https` | 80 / 443 | Webmail, admin, certificates |
| `ssh` | 22 | Admin login (default) |
| `cockpit`, `dhcpv6-client` | 9090, 546/udp | RHEL defaults; can be removed in `06-security-hardening/` |

### Commands

```bash
sudo firewall-cmd --state
sudo firewall-cmd --permanent --add-service={smtp,smtps,smtp-submission,imap,imaps,pop3,pop3s,http,https}
sudo firewall-cmd --reload
sudo firewall-cmd --list-services
timeout 5 bash -c 'echo > /dev/tcp/gmail-smtp-in.l.google.com/25' && echo "PORT 25 OPEN" || echo "PORT 25 BLOCKED"
getenforce
sudo ss -tlnp
locale | grep LANG
```

`{a,b,c}` is bash **brace expansion**: it becomes `--add-service=a --add-service=b ...`, so one command adds all services.

### What the output showed (real)
- `running` → firewalld is on.
- `success`, `success` → rules saved and reloaded.
- `cockpit dhcpv6-client http https imap imaps pop3 pop3s smtp smtp-submission smtps ssh` → all mail services allowed.
- `PORT 25 OPEN` → the ISP does not block outbound 25.
- `Enforcing` → SELinux is on.
- `ss -tlnp`: only `sshd` on `0.0.0.0:22` and `[::]:22`. Nothing else listens, so **no conflict** with mail ports, and port 53 is free (RHEL has no `systemd-resolved` stub, unlike Ubuntu).
- `LANG=en_US.UTF-8`.

![Firewall, port 25, SELinux, ss, locale](screenshots/15-firewall-port25-selinux-locale.png)

---

## Step 9: Lab DNS with dnsmasq (A, MX, PTR) and backup folder

### Basic terms

| Term | What it means | Why it matters |
|---|---|---|
| **DNS** | Turns names into IPs and back. Port 53. | Every mail delivery starts with DNS. |
| **A record** | Name → IP. | Clients and servers find the mail server. |
| **MX record** | "Mail for this domain goes to this server", with a priority (lower = first). | Without it nobody knows where to deliver `user@lab.example.com`. |
| **PTR record** | IP → name (reverse). The IP is written backwards under `in-addr.arpa`. | Receivers reject or spam mail when PTR does not match the FQDN. |
| **dnsmasq** | A small DNS server. | Our own lab phone book, since we do not own a real domain yet. |
| **bind-utils** | Package with `dig`, `host`, `nslookup`. | Already installed by the Server profile. |
| **`chmod 700`** | Only the owner (root) can read, write, enter. | Backups contain every mailbox. |

> **In simple words (example):**
> - **DNS** = the internet's phone book. **A** = "Rahim's house → House 126". **MX** = a company notice: "send all our letters to the mailroom". **PTR** = **caller ID**: "this number belongs to whom?".
> - **Forwarders (1.1.1.1, 8.8.8.8)** = our small local phone book only knows our lab; for other names it calls the big national directory.
> - **`/backup` with 700** = a locker only the manager can open. On the same disk it is a spare key kept inside the same house: fine for practice only.

### Commands

```bash
sudo dnf -y install dnsmasq bind-utils
sudo tee /etc/dnsmasq.d/lab.conf > /dev/null <<'EOF'
listen-address=127.0.0.1,192.168.1.126
bind-interfaces
no-hosts
server=1.1.1.1
server=8.8.8.8
domain=lab.example.com
address=/mail01.lab.example.com/192.168.1.126
mx-host=lab.example.com,mail01.lab.example.com,10
ptr-record=126.1.168.192.in-addr.arpa,mail01.lab.example.com
EOF
sudo systemctl enable --now dnsmasq          # start now AND at every boot
sudo nmcli con mod enp0s3 ipv4.dns 127.0.0.1 # the system now asks dnsmasq
sudo nmcli con up enp0s3
dig +short mail01.lab.example.com
dig +short MX lab.example.com
dig +short -x 192.168.1.126
ping -c 2 google.com
sudo mkdir -p /backup && sudo chmod 700 /backup && ls -ld /backup
```

| Config line | Meaning |
|---|---|
| `listen-address=127.0.0.1,192.168.1.126` + `bind-interfaces` | Answer only on these two addresses. |
| `no-hosts` | Answer only from this config, not from `/etc/hosts`. |
| `server=...` | Upstream DNS for all other names. |
| `address=/mail01.lab.example.com/192.168.1.126` | A record. |
| `mx-host=lab.example.com,mail01.lab.example.com,10` | MX record, priority 10. |
| `ptr-record=126.1.168.192.in-addr.arpa,mail01.lab.example.com` | PTR record. |

### What the output showed (real)
- `Package bind-utils-32:9.16.50-12.el9_9.1.x86_64 is already installed.`
- dnsmasq `2.85-21.el9_9` installed from `rhel-9-for-x86_64-appstream-rpms`. The first install from AppStream also imported Red Hat's **GPG keys** (`Key imported successfully`): dnf checks every package's signature against these keys, so a tampered package would be refused.
- `Created symlink ... dnsmasq.service` → enabled at boot. No port-53 error this time (on Ubuntu there was one).
- `192.168.1.126` → A record OK.
- `10 mail01.lab.example.com.` → MX record OK.
- `mail01.lab.example.com.` → PTR record OK (only one answer, thanks to `no-hosts`).
- `ping google.com`: `0% packet loss` → forwarding works.
- `drwx------. 2 root root 6 Dec 13 02:31 /backup` → only root can open it. The `.` after the permissions means the folder has an **SELinux label**.

![dnsmasq, DNS records, backup](screenshots/16-dnsmasq-dns-backup.png)

---

## Step 10: Snapshot

> **In simple words (example):** A **snapshot** is a **save point in a video game**. Save before the hard level (installing the mail platform). If it goes wrong, load the save in seconds instead of reinstalling RHEL.

**Current State (changed)** under a snapshot = you kept playing after the save. Anything done after the save point is **not** in it.

### What was done (real)
VM powered off → VirtualBox → `mail01-rhel9` → **Snapshots** → **Take** → name **`01-prereq-done`** → **Ok**.

![Take snapshot](screenshots/17-take-snapshot.png)

Taken at **2026-12-13 02:35 (+06)**, after **all** steps above (registration, host name, static IP, firewall, dnsmasq, `/backup`). So this save point is the complete, ready-to-install RHEL server. The VM list now shows `mail01-rhel9 (01-prereq-done)`.

![Snapshot 01-prereq-done](screenshots/18-snapshot-01-prereq-done.png)

**Next:** install the mail platform in `02-deployment/`. If the install breaks, restore `01-prereq-done`.

---

## Step 11: Reach the server from another machine (Kali)

> **In simple words (example):** Until now we only checked the server **from inside**. Now a neighbour (the Kali VM) knocks on the doors **from outside**.
> - **ping** = ringing the doorbell: is anybody home?
> - **`nc -vz` on a port** = trying a specific room's door handle.
>   - `open` = someone is in the room and opens the door (SSH on port 22).
>   - `Connection refused` = the building and the corridor are fine and the guard let us through, but the **room is empty**: nobody is listening on port 25 yet, because no mail software is installed.
>   - (A **timeout** would mean the guard, i.e. the firewall, silently turned us away. We did not get that.)

### Basic terms

| Term | What it means |
|---|---|
| **Test client** | A separate machine used to test the server like a real user or another mail server would. Here: Kali Linux VM, `192.168.1.198` (bridged, DHCP). |
| **`nc` (netcat)** | A tool that opens a raw network connection. `-v` = verbose (tell me what happened), `-z` = only check if the port answers, send no data. |
| **`open`** | A program is listening on that port and accepted the connection. |
| **`Connection refused`** | The machine is reachable and the firewall let the packet in, but **no program listens** on that port. |
| **Timeout / filtered** | No answer at all: usually a firewall dropping the packet. |
| **Inverse host lookup failed** | `nc` tried a PTR lookup for the IP. Kali asks the home router for DNS, not our dnsmasq, so it does not know the lab names. Harmless. |

### Kali setup note (real)
Kali had an old static profile (`192.168.100.20`) from earlier practice, which is not on this network. It was switched to the DHCP profile **"Auto Ethernet"** and got `192.168.1.198/24`.

### Commands (on Kali)

```bash
ip -br a
R=192.168.1.126      # RHEL  (mail01)
U=192.168.1.159      # Ubuntu (mail02)
ping -c 2 $R
ping -c 2 $U
nc -vz $R 22
nc -vz $R 25
nc -vz $U 22
nc -vz $U 25
```

`R=...` and `U=...` store the IPs in short **variables**, so `$R` and `$U` can be reused.

### What the output showed (real)

| Test | RHEL `192.168.1.126` | Ubuntu `192.168.1.159` | Meaning |
|---|---|---|---|
| `ping` | 2/2 received, 0% loss, ~1 ms | 2/2 received, 0% loss, ~0.8 ms | Same LAN, network works |
| Port 22 (SSH) | `open` | `open` | sshd listening, firewall allows |
| Port 25 (SMTP) | `Connection refused` | `Connection refused` | Firewall allows, **no mail software yet** (expected) |

![Kali reachability test](screenshots/19-kali-reachability.png)

**Result for checklist item 9: done for prerequisites.** From outside (Kali), the server is reachable and the firewall lets traffic through to the right ports.

**The other half (not tested yet, moved to `02-deployment/`):** after a platform is installed, from Kali:

| Check | Command | Expected |
|---|---|---|
| Mail ports open | `nc -vz 192.168.1.126 25 465 587 993 995 443` | every port `open` |
| SMTP greeting (banner) | `nc 192.168.1.126 25` | a line starting with `220 ... ESMTP` |
| Full health check | `./scripts/mail-diag.sh lab.example.com <fqdn>` | ports open, TLS certificates shown |

This is tracked in the post-install checklist of each platform under [`02-deployment/rhel/`](../../02-deployment/rhel/README.md).

---

## Known issues / notes

| Issue | Cause | Fix / note |
|---|---|---|
| Host name became `mail.lab.example.com` | Typo in the installer's host name field | `sudo hostnamectl set-hostname mail01.lab.example.com` (Step 5) |
| Prompt still shows `[rafat@mail ~]` after the fix | The prompt is set when the shell starts | Log out and in again |
| `/home` took 23 GB | Automatic partitioning | XFS cannot shrink; kept it. Mail data stays on `/` (46 GB free) |
| `cockpit` and `dhcpv6-client` open in firewalld | RHEL defaults | Remove in `06-security-hardening/` if not needed |
| `/backup` is on the same virtual disk | | Practice only. Real backups go to another disk or host (see `../../07-backup-restore/`) |

## Ubuntu vs RHEL: what was different in practice

| Item | Ubuntu (mail02) | RHEL (mail01) |
|---|---|---|
| Registration | Not needed | Required before `dnf` works |
| Static IP | netplan YAML | `nmcli` |
| `/etc/hosts` gotcha | `127.0.1.1` line to remove | Typo in installer host name |
| Disk | `/` got half the disk; extended with `lvextend` | `/home` 23 GB separate; XFS cannot shrink |
| Port 53 | Clash with `systemd-resolved` | Free |
| Security layer | AppArmor (38 profiles enforce) | SELinux Enforcing |
| Updates after install | 69 pending | Nothing to do |

## Lessons learned
> **Fill in.**
