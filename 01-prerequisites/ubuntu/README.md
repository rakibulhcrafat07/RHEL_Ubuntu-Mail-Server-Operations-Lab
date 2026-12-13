# Pre-deployment Checklist: Ubuntu

Server: `mail02.lab.example.com`, Ubuntu 22.04.5 LTS, VirtualBox lab. Date: 2026-12-12 / 13 (Asia/Dhaka).

**Status: complete.** 15 of 16 done; item 13 (separate mail-store volume) skipped on purpose for the lab.

All screenshots are in [`screenshots/`](screenshots/). The virtual disk serial is greyed out, following [`SANITIZATION.md`](../../SANITIZATION.md).

## Checklist

| # | Item | Command | Result on mail02 | Evidence | Done |
|---|---|---|---|---|---|
| 1 | OS supported | `cat /etc/os-release` | Ubuntu 22.04.5 (supported by Zimbra, Carbonio, Stalwart) | [05](screenshots/05-first-login-console.png) | ✅ |
| 2 | Hostname is FQDN | `hostname -f` | `mail02.lab.example.com` | [07](screenshots/07-hostname-timezone-route.png), [08](screenshots/08-login-after-reboot.png) | ✅ |
| 3 | `/etc/hosts` entry | `getent hosts $(hostname -f)` | `192.168.1.159  mail02.lab.example.com  mail02` | [08](screenshots/08-login-after-reboot.png) | ✅ |
| 4 | A record | `dig +short A <fqdn>` | lab DNS (dnsmasq) | [12](screenshots/12-resolver-mx-ping.png) | ✅ |
| 5 | MX record | `dig +short MX <domain>` | lab DNS, priority 10 | [12](screenshots/12-resolver-mx-ping.png) | ✅ |
| 6 | PTR record | `dig +short -x <IP> @127.0.0.1` | lab DNS | [15](screenshots/15-ptr-check-dnsmasq.png) | ✅ |
| 7 | Time sync | `timedatectl` | Asia/Dhaka, NTP synced | [07](screenshots/07-hostname-timezone-route.png) | ✅ |
| 8 | Resolver | `dig <name> @127.0.0.1` | `127.0.0.1` (dnsmasq) | [12](screenshots/12-resolver-mx-ping.png) | ✅ |
| 9 | Network path and firewall from outside | `ping`, `nc -vz 192.168.1.159 22/25` from Kali (Step 11) | ping OK, 22 `open`, 25 `Connection refused` = reachable, firewall allows. Open mail ports + SMTP banner are checked in `02-deployment/` | [17](screenshots/17-kali-reachability.png) | ✅ |
| 10 | Outbound port 25 | `timeout 5 bash -c 'echo > /dev/tcp/<remote-mx>/25'` | open | [09](screenshots/09-port25-check.png) | ✅ |
| 11 | Firewall | `sudo ufw status numbered` | ufw active, mail ports allowed | [10](screenshots/10-ufw-rules.png) | ✅ |
| 12 | AppArmor mode | `sudo aa-status` | loaded, 38 profiles enforce | [13](screenshots/13-ptr-apparmor-locale.png) | ✅ |
| 13 | Separate mail-store volume | `lsblk`, `df -h` | ⚠️ No. Lab decision: single `/` (~77 GB) | [04](screenshots/04-install-storage-summary.png), [08](screenshots/08-login-after-reboot.png) | ⚠️ |
| 14 | RAM / CPU | `free -h`, `nproc` | 8 GB / 4 vCPU | [01](screenshots/01-vm-hardware.png) | ✅ |
| 15 | Backup target | `ls -ld /backup` | `/backup` (same disk; lab only) | [14](screenshots/14-no-hosts-backup.png) | ✅ |
| 16 | Locale | `locale \| grep LANG` | `en_US.UTF-8` | [13](screenshots/13-ptr-apparmor-locale.png) | ✅ |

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

## The big picture: how one email travels (simple example)

Before the details, here is the whole journey in one everyday story. Every step in this file prepares one piece of it.

Imagine `user1@lab.example.com` sends a mail to `friend@gmail.com`:

| # | What happens | Everyday example | Prepared in |
|---|---|---|---|
| 1 | The mail program connects to **our server** on port 587 and logs in. | You walk to the post office counter and show your ID. | Step 6 (ports, firewall) |
| 2 | Our server asks **DNS**: "Where does gmail.com take its mail?" DNS answers with Gmail's **MX** record. | You look up the company's mailroom address in a phone book. | Step 7 (DNS, MX) |
| 3 | Our server opens a connection to Gmail on **port 25** and says "Hello, I am `mail02.lab.example.com`". | The postman drives to the other company's gate and introduces himself by full name. | Step 4 (FQDN), Step 6 (outbound 25) |
| 4 | Gmail checks the **PTR** record of our IP: does this IP really belong to `mail02.lab.example.com`? | The guard at the gate checks the caller ID: does the name match the number? | Step 8 (PTR) |
| 5 | Gmail checks the time on our signatures and certificates. | A cheque with a wrong date is refused. | Step 4 (NTP time sync) |
| 6 | Gmail accepts the mail. | The parcel is delivered. | |

If any one piece is missing, the mail is late, lands in spam, or is refused. That is why we check all of them **before** installing the mail software.

## Step 1: Create the VM

> **In simple words (example):** A **VM** (virtual machine) is a computer inside your computer. Think of your PC as a big house and the VM as one rented room: it gets its own share of RAM, CPU and disk, and whatever breaks inside the room does not break the house.
> 
> **Bridged** network means the room gets its **own door to the street**: the home router sees the VM as a separate device with its own IP, like a new phone joining your Wi-Fi. (The other choice, NAT, is like sharing the house's door: outsiders cannot reach the room directly.)

VirtualBox → New: 8192 MB RAM, 4 CPUs, 80 GB disk. Network adapter set to **Bridged** so the VM gets its own LAN address and Kali/Windows can reach it.

![VM hardware: 8192 MB, 4 CPU](screenshots/01-vm-hardware.png)

![Network: Bridged Adapter](screenshots/02-vm-network-bridged.png)

## Step 2: Install Ubuntu (storage)

> **In simple words (example):** **LVM** is like a cupboard with **movable shelves**. Without LVM, shelf sizes are fixed forever. With LVM, you can later move a shelf and give one section more space without emptying the cupboard. That is exactly what we did in Step 5.4: `/` grew from 39 GB to 78 GB without reinstalling.

Guided storage: use entire 80 GB disk, **set up as LVM group**, no LUKS. The installer only gives `/` about 39 GB and leaves ~39 GB free in the VG, so `/` was extended after install.

![Guided storage with LVM](screenshots/03-install-guided-storage-lvm.png)

![Storage summary: / 38.996G, 39G free in ubuntu-vg](screenshots/04-install-storage-summary.png)

## Step 3: First login (console and SSH)

> **In simple words (example):** - **Console** = sitting **at the computer** with its own keyboard and screen.
> - **SSH** = controlling the computer **from another room by phone**, on a secure (encrypted) line. You type on your Windows PC; the commands run on the VM.
> 
> Real servers are in data centers far away, so admins almost always use SSH. The console is the spare key for when the network is broken.
> 
> The first time you connect, SSH shows a **fingerprint** and asks `yes/no`. That is like saving a new contact's number: next time SSH checks it is the same server, and warns you if someone pretends to be it.

### What happened
After the install finished and the VM rebooted, we logged in two ways:
1. **Console**: directly in the VirtualBox window.
2. **SSH**: from Windows Terminal, over the network.

### Basic terms

| Term | What it means | Why it matters for a mail server |
|---|---|---|
| **Console** | The screen and keyboard attached directly to the machine. In a VM, the VirtualBox window. | Works even when the network is broken. Your last way in. |
| **SSH** (Secure Shell) | An encrypted remote login over the network, on TCP port 22. Command: `ssh user@IP`. | Real servers sit in a data center. You manage them only over SSH. Copy and paste also works, which the console does not do well. |
| **Kernel** | The core of the OS that talks to the hardware. `5.15.0-208-generic` is the version. | Some software only supports certain kernels. Note it in every record. |
| **LTS** (Long Term Support) | An Ubuntu release that gets security updates for 5 years (22.04 = April 2022). | Servers should run LTS, never short-life releases. |
| **Network interface** | The virtual network card inside the VM. Here it is named `enp0s3`. | Commands like `ip a` and netplan files use this name. |
| **IP address** | The machine's address on the network. Here `192.168.1.159`. | Everything (DNS, firewall, clients) points to this address. |

### How to read the login screen
- `Welcome to Ubuntu 22.04.5 LTS (GNU/Linux 5.15.0-208-generic x86_64)`: OS version, kernel, and CPU type (64-bit).
- `Usage of /: 18.9% of 38.09GB`: the root filesystem is only ~38 GB. The installer left half the disk unused (see Step 2). Fixed in Step 5.
- `Memory usage: 3%`: the VM has plenty of free RAM before any mail software.
- `IPv4 address for enp0s3: 192.168.1.159`: the IP the VM got from the router.
- `69 updates can be applied immediately`: packages are out of date. Fixed in Step 5.

![First console login](screenshots/05-first-login-console.png)

The SSH login shows the same banner, plus `Last login: ...`, which proves SSH works:

```bash
# From Windows Terminal / PowerShell on the host PC
ssh rafat@192.168.1.159
```

![First SSH login](screenshots/06-first-ssh-login.png)

### Check yourself
- Can you log in over SSH? If not, check that the VM network is **Bridged** (Step 1) and that `openssh-server` was selected during install.

---

## Step 4: Hostname, time zone, cleanup

> **In simple words (example):** - **Hostname** = a person's first name: `mail02`.
> - **Domain** = the family name / address: `lab.example.com`.
> - **FQDN** = full name + address: `mail02.lab.example.com`. A postman needs the full address, not just "Rahim".
> - **`/etc/hosts`** = a small note stuck on your own fridge: "my name = this address". The computer reads it before asking anyone else.
> - **NTP** = setting your watch by the official time on TV every day. If the mail server's watch is 10 minutes wrong, other servers think its letters are **forged or expired**, like a ticket with a wrong date.

### Basic terms

| Term | What it means | Why it matters for a mail server |
|---|---|---|
| **Hostname** | The machine's own name. Short form: `mail02`. | Shown in prompts, logs, and mail headers. |
| **Domain** | A name space that you control. Here the lab domain `lab.example.com`. | Mail addresses look like `user@lab.example.com`. |
| **FQDN** (Fully Qualified Domain Name) | Hostname + domain: `mail02.lab.example.com`. | Mail servers introduce themselves with the FQDN (the SMTP `HELO`/`EHLO` greeting). If it is not a real FQDN, other servers distrust or reject your mail. Zimbra and Carbonio refuse to install without it. |
| **`/etc/hosts`** | A small local file that maps names to IPs, checked before DNS. | The server must be able to find its own FQDN even if DNS is down. |
| **Time zone** | The local clock offset. `Asia/Dhaka` = UTC+6. | Log timestamps make sense when you troubleshoot. |
| **NTP** (Network Time Protocol) | Keeps the clock correct by asking time servers on the internet. | TLS certificates, DKIM signatures and logins all check time. A clock that is a few minutes wrong breaks them. |
| **`sudo`** | Run one command as the administrator (root). | Most setup commands change system files and need it. |
| **`apt autoremove`** | Removes packages that nothing needs any more. | Smaller system, fewer things to patch. |

### Commands and what each one does

```bash
sudo hostnamectl set-hostname mail02.lab.example.com   # set the permanent hostname to the FQDN
sudo timedatectl set-timezone Asia/Dhaka               # set the time zone
sudo apt autoremove -y                                 # remove unused packages (-y = answer "yes")
hostname -f                                            # print the FQDN (-f = full)
timedatectl                                            # show clock, time zone, NTP status
ip route                                               # show the routing table (where traffic goes)
```

### What the output showed (real)

1. **Error:** `sudo: unable to resolve host mail02.lab.example.com: No address associated with hostname`
   and `hostname: No address associated with hostname`.
   - **Why:** we gave the machine a new name, but nothing yet told it which IP that name has (`/etc/hosts` still had the old name on `127.0.1.1`).
   - **Fix:** in Step 5.1: remove the `127.0.1.1 ...` line that the Ubuntu installer adds, and add `192.168.1.159 mail02.lab.example.com mail02`. Order matters: **IP, then FQDN, then short name**.

2. **`timedatectl`:**
   - `Time zone: Asia/Dhaka (+06, +0600)`: time zone set.
   - `System clock synchronized: yes`: NTP is working. This is the line that matters.
   - `NTP service: active`: the time sync service (`systemd-timesyncd`) is running.
   - `RTC in local TZ: no`: the hardware clock stays in UTC, which is correct for Linux.

3. **`ip route`:**
   - `default via 192.168.1.1 dev enp0s3 proto dhcp ...`: all internet traffic goes to the router `192.168.1.1`.
   - `proto dhcp` means the IP was still **given by the router automatically** (DHCP). A server needs a fixed IP, so this is changed in Step 5.

4. `cat /etc/netplan/*.yaml` gave `cat: /etc/netplan/50-cloud-init.yaml: Permission denied`: netplan files are readable only by root. Use `sudo cat`. This is the cloud-init DHCP config that Step 5.2 replaces.

![Hostname, timedatectl, ip route](screenshots/07-hostname-timezone-route.png)

---

## Step 5: Fix /etc/hosts, static IP, extend `/`, upgrade, reboot

> **In simple words (example):** - **DHCP** = staying in a hotel: you get **any free room number** each time.
> - **Static IP** = owning a house: the address **never changes**. A mail server must own a house, because everyone (DNS, clients, other servers) must always find it at the same address.
> - **Gateway** = the main gate of your area. To go anywhere outside, you pass through it. Here the gate is the home router `192.168.1.1`.
> - **DNS servers in netplan** = the phone book the server uses to look up names.
> - **`ping` by IP vs by name** = calling a number directly vs looking it up in the phone book first. If the direct call works but the name does not, the **phone book** is the problem, not the phone line (Step 5.3).

### Basic terms

| Term | What it means | Why it matters for a mail server |
|---|---|---|
| **DHCP** | The router hands out IPs automatically. The IP can change. | If the mail server's IP changes, DNS, firewall rules and clients all break. |
| **Static IP** | An IP you set by hand that never changes. | Required for any server. |
| **Gateway** | The router that forwards traffic to other networks and the internet. Here `192.168.1.1`. | Without it the server cannot send mail out. |
| **`/24`** (subnet mask) | Means the first 3 numbers (`192.168.1.`) are the local network: 256 addresses. | Same as `255.255.255.0`. |
| **netplan** | Ubuntu's network configuration tool. You write a YAML file in `/etc/netplan/`, then run `netplan apply`. | This is where the static IP lives. |
| **YAML** | A text format where **indentation (spaces) is meaning**. Never use tabs. | A single wrong space breaks the network config. |
| **cloud-init** | A tool that configures a machine on first boot. On Ubuntu Server it writes `/etc/netplan/50-cloud-init.yaml` (DHCP). | It can overwrite your static IP on reboot, so its network part is disabled. |
| **systemd-resolved** | Ubuntu's built-in DNS helper. Programs ask it (on `127.0.0.53`), it asks the real DNS servers. | It has to pick up new DNS servers after a network change. |
| **LVM** (Logical Volume Manager) | A layer between disks and filesystems: disk → **PV** (physical volume) → **VG** (volume group, a pool) → **LV** (logical volume, what you format and mount). | You can grow a filesystem later without reinstalling. That is how `/` grew from 39 GB to 78 GB here. |
| **Extent** | The block size LVM counts in (4 MiB by default). | Output shows sizes in extents too. |
| **Filesystem resize** | Growing the LV makes the "box" bigger; the filesystem inside (ext4) must be grown too. | Without it, `df` still shows the old size. |
| **Reboot** | Restart. | Proves the settings survive a restart. A setting that is lost on reboot is not done. |

### 5.1 Fix `/etc/hosts` (the error from Step 4)

```bash
sudo sed -i '/127.0.1.1/d' /etc/hosts                                         # delete the line that contains 127.0.1.1
echo "192.168.1.159 mail02.lab.example.com mail02" | sudo tee -a /etc/hosts   # add: IP  FQDN  short name
hostname -f
```

| Part | Meaning |
|---|---|
| `sed -i '/PATTERN/d' FILE` | Delete every line that matches the pattern, editing the file in place. |
| `tee -a` | Append the line to the file (as root, through `sudo`). |

**Real output:**
```text
sudo: unable to resolve host mail02.lab.example.com: No address associated with hostname
sudo: unable to resolve host mail02.lab.example.com: No address associated with hostname
192.168.1.159 mail02.lab.example.com mail02
mail02.lab.example.com
```
The two `sudo` warnings come from the commands that ran **before** the fix was written. The last line, `mail02.lab.example.com`, is `hostname -f` working. Fixed.

### 5.2 Static IP with netplan

```bash
echo "network: {config: disabled}" | sudo tee /etc/cloud/cloud.cfg.d/99-disable-network-config.cfg
sudo mv /etc/netplan/50-cloud-init.yaml /root/50-cloud-init.yaml.bak
sudo tee /etc/netplan/01-static.yaml > /dev/null <<'EOF'
network:
  version: 2
  ethernets:
    enp0s3:
      dhcp4: false
      addresses: [192.168.1.159/24]
      routes:
        - to: default
          via: 192.168.1.1
      nameservers:
        addresses: [1.1.1.1, 8.8.8.8]
EOF
sudo chmod 600 /etc/netplan/01-static.yaml
sudo netplan apply
ip -br a
ping -c 3 google.com
```

| Line | Meaning |
|---|---|
| `network: {config: disabled}` → `99-disable-network-config.cfg` | Tell cloud-init to stop managing the network, so it never rewrites the config on boot. |
| `mv 50-cloud-init.yaml /root/...bak` | Move the old DHCP config out of `/etc/netplan/` (kept as a backup, not deleted). |
| `enp0s3:` | The network card this config is for. |
| `dhcp4: false` | Do not ask the router for an IP. |
| `addresses: [192.168.1.159/24]` | The fixed IP and network size. |
| `routes: - to: default via: 192.168.1.1` | Send all non-local traffic to the router (the gateway). |
| `nameservers: addresses: [1.1.1.1, 8.8.8.8]` | DNS servers (Cloudflare and Google). Changed to `127.0.0.1` in Step 7. |
| `chmod 600` | Only root can read/write the file. netplan warns if the file is readable by others. |
| `netplan apply` | Load the new config now. |
| `ip -br a` | Brief list of interfaces and their IPs. |

**Real output:**
```text
network: {config: disabled}
lo               UNKNOWN        127.0.0.1/8 ::1/128
enp0s3           UP             192.168.1.159/24 fe80::a00:27ff:fe39:3928/64
ping: google.com: Temporary failure in name resolution
```
- `enp0s3 UP 192.168.1.159/24`: the static IP is active.
- `fe80::...`: an automatic IPv6 link-local address. Normal, ignore it.
- **Problem:** `Temporary failure in name resolution` = DNS does not work yet.

### 5.3 Fix the DNS failure

First find out whether it is the **network** or only **DNS**:

```bash
ping -c 3 1.1.1.1                         # ping an IP directly, no DNS needed
sudo systemctl restart systemd-resolved   # make the DNS helper reload the new DNS servers
resolvectl status enp0s3                  # which DNS servers does enp0s3 use now?
ping -c 3 google.com                      # try a name again
```

**Real output:**
```text
3 packets transmitted, 3 received, 0% packet loss          <- ping 1.1.1.1 works: network and gateway are fine
Link 2 (enp0s3)
     DNS Servers: 1.1.1.1 8.8.8.8                          <- the new DNS servers are in use
PING google.com (142.250.204.174) ...
3 packets transmitted, 3 received, 0% packet loss          <- names resolve again
```
- **Cause:** after `netplan apply`, `systemd-resolved` had not yet picked up the new DNS servers.
- **Fix:** `sudo systemctl restart systemd-resolved`.
- **Lesson:** when "ping by name" fails, always try "ping by IP". If the IP works, the problem is DNS, not the network.

### 5.4 Extend `/` to the whole disk

The installer gave `/` only ~39 GB and left ~39 GB unused in the volume group (Step 2).

```bash
sudo lvextend -l +100%FREE /dev/ubuntu-vg/ubuntu-lv   # give the LV all free space in the VG
sudo resize2fs /dev/ubuntu-vg/ubuntu-lv               # grow the ext4 filesystem to fill the LV
df -h /                                               # show the new size
```

| Part | Meaning |
|---|---|
| `lvextend` | Make a logical volume bigger. |
| `-l +100%FREE` | `-l` counts in extents; `+100%FREE` = add all free space. |
| `/dev/ubuntu-vg/ubuntu-lv` | The LV path: `/dev/<VG name>/<LV name>`. |
| `resize2fs` | Grow (or shrink) an ext2/3/4 filesystem. Works **online**, while mounted. |
| `df -h /` | Disk free for `/`, human-readable sizes. |

**Real output:**
```text
Size of logical volume ubuntu-vg/ubuntu-lv changed from <39.00 GiB (9983 extents) to <78.00 GiB (19967 extents).
Logical volume ubuntu-vg/ubuntu-lv successfully resized.
resize2fs 1.46.5 (30-Dec-2021)
Filesystem at /dev/ubuntu-vg/ubuntu-lv is mounted on /; on-line resizing required
The filesystem on /dev/ubuntu-vg/ubuntu-lv is now 20446208 (4k) blocks long.

Filesystem                         Size  Used Avail Use% Mounted on
/dev/mapper/ubuntu--vg-ubuntu--lv   77G  7.3G   66G  10% /
```
- LV grew from 39 GiB to 78 GiB, and the filesystem followed. `/` now has **66 GB free**.
- `/dev/mapper/ubuntu--vg-ubuntu--lv` is the same LV under another name (dashes are doubled in mapper names).
- Shortcut for next time: `sudo lvextend -r -l +100%FREE ...` (`-r` runs the filesystem resize for you).
- The first `Sorry, try again.` was just a mistyped sudo password.

### 5.5 Upgrade all packages

```bash
sudo apt update && sudo apt -y upgrade
```

| Part | Meaning |
|---|---|
| `apt update` | Download the latest package lists. Installs nothing. |
| `&&` | Run the next command only if the first one succeeded. |
| `apt -y upgrade` | Install all available updates; `-y` = answer yes. |

**Real output (summary):**
- `63 packages can be upgraded.`
- `62 upgraded, 7 newly installed, 0 to remove and 1 not upgraded.`
- `The following packages have been kept back: tmux`: `upgrade` will not install an update that needs a new extra package. Harmless here. (`sudo apt full-upgrade` would take it.)
- Updated packages include security-relevant ones: `apparmor`, `cryptsetup`, `lvm2`, `netplan.io`, `nftables`, `snapd`.

### 5.6 Reboot and check

```bash
sudo reboot
```

**Real output after reboot (console):**
- `Ubuntu 22.04.5 LTS mail02.lab.example.com tty1`: the login screen now shows the **FQDN**.
- `Usage of /: 9.4% of 76.47GB`: `/` is **~77 GB**. The extend survived the reboot.
- `0 updates can be applied immediately`: fully upgraded.
- `IPv4 address for enp0s3: 192.168.1.159`: same IP after reboot. The static IP works.
- `Last login: ... from 192.168.1.129 on pts/0`: the previous login came over SSH from the host PC.
- The first `Login incorrect` was just a mistyped password.

![Login after reboot: FQDN, 76.47GB, 0 updates](screenshots/08-login-after-reboot.png)

---

## Step 6: Outbound port 25 and firewall

> **In simple words (example):** - **IP address** = the building's address. **Port** = the **room number** inside the building. Port 25 is the mail room, 443 is the web reception, 22 is the admin office (SSH).
> - **Firewall** = the **security guard** at the building entrance with a list: "Visitors for rooms 22, 25, 465, 587, 110, 143, 993, 995, 80, 443 may enter. Everyone else, go away."
> - **Outbound port 25 blocked** = the area's post office refuses to carry your letters to other cities. Many ISPs do this to stop spam. You could still **receive** letters, but never **send** them. Our test showed it is **open**.
> - **Allow SSH first** = before the guard starts work, tell him to let **you** in, or you lock yourself out of your own building.

### Basic terms

| Term | What it means | Why it matters for a mail server |
|---|---|---|
| **Port** | A numbered door on an IP address. Each service listens on its own port. | Mail uses several ports (table below). |
| **TCP** | The reliable connection type used by mail, web and SSH. | All mail ports are TCP. |
| **Listening** | A program waiting for connections on a port. | `ss -tlnp` shows who listens where. Two programs cannot listen on the same port. |
| **Inbound / outbound** | Traffic coming in to the server / going out from it. | A mail server needs **both** directions on port 25. |
| **Firewall** | Rules that allow or block traffic. | Only the ports you need should be open. |
| **ufw** (Uncomplicated Firewall) | Ubuntu's simple firewall front end. | RHEL uses `firewalld` instead. |

### Mail ports, one by one

| Port | Name | Used for |
|---|---|---|
| 25 | SMTP | Server-to-server mail. Other mail servers deliver to you here, and you deliver to them on their port 25. |
| 465 | SMTPS | Mail clients (Outlook, Thunderbird, phone) **send** mail, encrypted from the first byte (implicit TLS). |
| 587 | Submission | Mail clients **send** mail, encryption started with `STARTTLS`. |
| 110 / 995 | POP3 / POP3S | Clients **download** mail. 995 is the encrypted version. |
| 143 / 993 | IMAP / IMAPS | Clients **read** mail that stays on the server. 993 is the encrypted version. |
| 80 / 443 | HTTP / HTTPS | Webmail, admin pages, and Let's Encrypt certificate checks. |
| 22 | SSH | Your admin login. Keep it open or you lock yourself out. |

### Commands and what each one does

```bash
sudo ufw status                 # is the firewall on? ("inactive" at first)
sudo ss -tlnp                   # -t TCP, -l listening, -n numbers not names, -p show the program
timeout 5 bash -c 'echo > /dev/tcp/gmail-smtp-in.l.google.com/25' \
  && echo "PORT 25 OPEN" || echo "PORT 25 BLOCKED"
```

The last line tries to open a TCP connection to one of Gmail's mail servers on port 25, and gives up after 5 seconds.
- `/dev/tcp/HOST/PORT` is a bash feature that opens a network connection.
- `&&` runs the next command only if the connection worked. `||` runs only if it failed.

**Why test this?** Many home ISPs and cloud providers **block outbound port 25** to stop spam. If it is blocked, your server can receive mail but can never deliver to Gmail, Outlook and others.

### What the output showed (real)
- `Status: inactive`: the firewall was off.
- Only two programs were listening:
  - `127.0.0.53%lo:53` → `systemd-resolved` (Ubuntu's built-in DNS helper, port 53 on loopback only).
  - `0.0.0.0:22` and `[::]:22` → `sshd` (SSH, on all IPv4 and IPv6 addresses).
  - So **nothing** uses the mail ports yet. Good: no conflict for the mail platform.
- `PORT 25 OPEN`: the ISP does **not** block outbound port 25.

![Port 25 check](screenshots/09-port25-check.png)

### Turn on the firewall

```bash
sudo ufw allow OpenSSH              # allow SSH FIRST, or enabling the firewall can cut your session
sudo ufw allow 25,465,587/tcp       # SMTP and submission
sudo ufw allow 143,993,110,995/tcp  # IMAP and POP3
sudo ufw allow 80,443/tcp           # web
sudo ufw --force enable             # turn the firewall on (--force = skip the yes/no question)
sudo ufw status numbered            # list the rules with numbers
```

### What the output showed (real)
- `Rules updated` and `Rules updated (v6)`: each rule was added for IPv4 and IPv6.
- `Firewall is active and enabled on system startup`: it stays on after reboot.
- 8 rules: 4 for IPv4, 4 for IPv6, all `ALLOW IN` from `Anywhere`.

![ufw active with mail ports](screenshots/10-ufw-rules.png)

---

## Step 7: Lab DNS with dnsmasq (A, MX)

> **In simple words (example):** **DNS** is the **phone book** of the internet: you know a name, it gives you the number.
> 
> - **A record** = "Rahim's house → House 159, Road 1". (`mail02.lab.example.com → 192.168.1.159`)
> - **MX record** = a company's notice: "**Send all our letters to the mailroom on floor 2**". (`mail for lab.example.com → mail02.lab.example.com`). Without it, a postman has a letter for `user@lab.example.com` and no idea where to take it.
> - **MX priority** = "first try mailroom A (10); if closed, try mailroom B (20)". Lower number = tried first.
> - **Forwarder (1.1.1.1, 8.8.8.8)** = our small local phone book only knows our own lab. For any other name, it **calls the big national directory**.
> - **dnsmasq** = we printed our **own small phone book** for the lab, because we do not own a real domain yet.
> - **Port 53 clash** = two shopkeepers trying to sit at the same counter. `systemd-resolved` was already sitting at counter `127.0.0.53`; `bind-interfaces` told dnsmasq to take **its own** counters (`127.0.0.1` and `192.168.1.159`).

### Why we need this
We have **no real domain** yet. But mail software checks DNS during install and when delivering mail. So we run a small DNS server **on the VM itself** that answers for `lab.example.com`.

### Basic terms

| Term | What it means | Why it matters for a mail server |
|---|---|---|
| **DNS** (Domain Name System) | The internet's phone book: turns names into IPs and back. Uses port 53. | Every mail delivery starts with DNS lookups. |
| **Resolver** | The DNS server your machine asks. | If it is slow or wrong, mail is slow or fails. |
| **A record** | Name → IPv4 address. `mail02.lab.example.com → 192.168.1.159`. | Clients and servers find your mail server by this. |
| **MX record** (Mail Exchanger) | "Mail for this domain goes to this server." `lab.example.com → mail02.lab.example.com` with priority `10`. | Without an MX record, nobody knows where to deliver `user@lab.example.com`. |
| **Priority** (MX) | A number; **lower = tried first**. | With two mail servers, `10` is the main one and `20` the backup. |
| **Forwarder / upstream** | Where your DNS server sends questions it cannot answer itself. Here `1.1.1.1` (Cloudflare) and `8.8.8.8` (Google). | So `google.com` and other real names still work. |
| **dnsmasq** | A small, simple DNS server (and DHCP server). | Good for a lab. In production you use the DNS of your domain provider. |
| **`127.0.0.1`** (loopback) | "This machine itself." | The VM asks its own dnsmasq. |
| **`dig`** | A tool to ask DNS questions. `+short` = only the answer. `@127.0.0.1` = ask this server. | The main tool to check DNS records. |

### The config file, line by line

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
```

| Line | Meaning |
|---|---|
| `sudo tee FILE > /dev/null <<'EOF' ... EOF` | Write everything between the two `EOF` markers into the file, as root. `> /dev/null` hides the echo. |
| `listen-address=127.0.0.1,192.168.1.159` | Answer DNS only on these two addresses. |
| `bind-interfaces` | Open the port only on those addresses, not on all of them. **This is what avoids the clash with `systemd-resolved`** (see below). |
| `server=1.1.1.1` / `server=8.8.8.8` | Upstream DNS servers for everything else. |
| `domain=lab.example.com` | The local domain name. |
| `address=/mail02.lab.example.com/192.168.1.159` | The **A record**. |
| `mx-host=lab.example.com,mail02.lab.example.com,10` | The **MX record**: domain, mail server, priority. |

Then start it and test:

```bash
sudo systemctl restart dnsmasq                  # (re)start the service with the new config
sudo systemctl enable dnsmasq                   # start it automatically on every boot
dig +short @127.0.0.1 mail02.lab.example.com    # A record
dig +short @127.0.0.1 MX lab.example.com        # MX record
dig +short @127.0.0.1 google.com                # forwarding to the internet works
```

### What the output showed (real)

1. **Error during `apt install`:**
   ```text
   dnsmasq: failed to create listening socket for port 53: Address already in use
   FAILED to start up
   ```
   - **Why:** right after install, dnsmasq starts with its default config, which tries to take port 53 on **all** addresses. But `systemd-resolved` already holds port 53 on `127.0.0.53` (we saw it in Step 6). Two programs cannot share one port.
   - **Fix:** the `listen-address` + `bind-interfaces` lines. Now dnsmasq takes port 53 only on `127.0.0.1` and `192.168.1.159`, and `systemd-resolved` keeps `127.0.0.53`. The `restart` then worked.

2. **The `dig` answers prove it works:**
   - `192.168.1.159` → A record OK.
   - `10 mail02.lab.example.com.` → MX record OK (priority 10). The dot at the end means "full name".
   - Six `74.125.200.x` addresses → `google.com` resolved through the upstream servers.

![dnsmasq install, first start fails, dig works after config](screenshots/11-dnsmasq-install.png)

### Make the whole system use dnsmasq

```bash
sudo sed -i 's/addresses: \[1.1.1.1, 8.8.8.8\]/addresses: [127.0.0.1]/' /etc/netplan/01-static.yaml
sudo netplan apply
systemctl is-active dnsmasq
host -t MX lab.example.com
host mail02.lab.example.com
ping -c 2 google.com
```

| Command | What it does |
|---|---|
| `sed -i 's/OLD/NEW/' FILE` | Find and replace text inside a file. `-i` = edit the file in place. The `\[` and `\]` mean literal brackets. Here it changes the DNS servers in netplan from `[1.1.1.1, 8.8.8.8]` to `[127.0.0.1]`. |
| `netplan apply` | Load the changed network config. |
| `systemctl is-active dnsmasq` | Prints `active` if the service is running. |
| `host -t MX lab.example.com` | Like `dig`, but through the **normal system resolver**, so it proves the whole system now uses dnsmasq. |
| `ping -c 2 google.com` | Send 2 test packets. Proves DNS and internet both work. |

### What the output showed (real)
- `active`
- `lab.example.com mail is handled by 10 mail02.lab.example.com.`
- `mail02.lab.example.com has address 192.168.1.159`
- `2 packets transmitted, 2 received, 0% packet loss`, about 48 ms.

![Resolver to 127.0.0.1, MX/A/ping OK](screenshots/12-resolver-mx-ping.png)

---

## Step 8: PTR, AppArmor, locale

> **In simple words (example):** - **PTR record** = **caller ID**. A record answers "what is Rahim's number?"; PTR answers the reverse: "this number is calling, **whose number is it?**". When our server delivers mail, Gmail looks at our IP and checks the caller ID. If the name does not match, it is like an unknown number claiming to be your bank: **rejected or sent to spam**.
> - **AppArmor** = each employee gets a **key card** that opens only the rooms they need. Even if a program is hacked, it cannot walk into other rooms. *Enforce mode* = the doors really stay locked (not just logged).
> - **Locale `en_US.UTF-8`** = agreeing on **one language and one alphabet** in the office, so every form is filled the same way. Zimbra and Carbonio expect this exact setting.

### Basic terms

| Term | What it means | Why it matters for a mail server |
|---|---|---|
| **PTR record** (reverse DNS) | IP → name. The opposite of an A record. | Gmail, Outlook and most receivers check that your sending IP's PTR matches your FQDN. No PTR, or a wrong one, often means your mail is **rejected or sent to spam**. |
| **`in-addr.arpa`** | The special DNS zone for reverse lookups. The IP is written **backwards**: `192.168.1.159` → `159.1.168.192.in-addr.arpa`. | This is how a PTR record is named. |
| **AppArmor** | Ubuntu's security layer. Each program gets a **profile** that limits which files it can touch. | Same job as SELinux on RHEL. If a mail service fails with "permission denied" although file permissions look right, AppArmor can be the cause. |
| **Enforce mode** | AppArmor blocks anything the profile does not allow. (The other mode, *complain*, only logs.) | You must know the mode to troubleshoot. |
| **Locale** | Language and character set settings. `en_US.UTF-8` = US English, UTF-8 text. | Zimbra and Carbonio expect `en_US.UTF-8`. A wrong locale can break the installer or scripts. |

### Commands and what each one does

```bash
echo "ptr-record=159.1.168.192.in-addr.arpa,mail02.lab.example.com" | sudo tee -a /etc/dnsmasq.d/lab.conf
sudo systemctl restart dnsmasq
dig +short -x 192.168.1.159
sudo aa-status | head -3
locale | grep LANG
```

| Command | What it does |
|---|---|
| `echo "..." \| sudo tee -a FILE` | Add one line to the end of the file. `-a` = append (without it the file would be overwritten). |
| `dig +short -x IP` | Reverse lookup: which name has this IP? |
| `aa-status \| head -3` | AppArmor status, only the first 3 lines. |
| `locale \| grep LANG` | Show only the language lines. |

### What the output showed (real)
- `mail02.lab.example.com.` → the PTR record works.
- `mail02.` → a second, short answer. It comes from `/etc/hosts`, not from dnsmasq (cleaned up in Step 9).
- `apparmor module is loaded.` / `38 profiles are loaded.` / `38 profiles are in enforce mode.` → AppArmor is on and enforcing.
- `LANG=en_US.UTF-8` → locale is correct. (`LANGUAGE=` empty is normal.)

![PTR, AppArmor, locale](screenshots/13-ptr-apparmor-locale.png)

---

## Step 9: `no-hosts` and backup folder

> **In simple words (example):** - **`no-hosts`** = telling our phone book operator: "answer only from the **official phone book**, not from the sticky notes on the fridge". Cleaner and predictable answers.
> - **`/backup` with `chmod 700`** = a **locker that only the manager (root) can open**. Backups contain everyone's mail, so nobody else may look inside.
> - **Backup on the same disk** = keeping the spare house key **inside the same house**. Fine for practice, useless if the house burns down. Real backups go to another disk or another machine.

### Basic terms

| Term | What it means |
|---|---|
| **`no-hosts`** | A dnsmasq option: do **not** read `/etc/hosts`. Then dnsmasq answers only from its own config, which is cleaner. |
| **`/backup`** | A folder for backups. |
| **`chmod 700`** | File permissions: owner can read, write, enter (7); group nothing (0); others nothing (0). Backups contain every mailbox, so nobody else may read them. |
| **`drwx------`** | How `ls -l` shows `700` on a folder: `d` = directory, `rwx` = owner can read/write/enter, `------` = nobody else. |

### Commands and what each one does

```bash
sudo mkdir -p /backup && sudo chmod 700 /backup   # create the folder (-p = no error if it exists), then lock it down
echo "no-hosts" | sudo tee -a /etc/dnsmasq.d/lab.conf
sudo systemctl restart dnsmasq
dig +short -x 192.168.1.159
dig +short mail02.lab.example.com
ls -ld /backup                                    # -l long format, -d show the folder itself, not its contents
```

### What the output showed (real)
- `drwx------ 2 root root 4096 Dec 13 01:14 /backup` → folder exists, owned by root, only root can open it.
- `dig +short -x 192.168.1.159` still printed both `mail02.lab.example.com.` and `mail02.`.
  - **Why:** without `@127.0.0.1`, `dig` asks the system resolver, and Ubuntu's `systemd-resolved` **also** answers from `/etc/hosts`. So the short name still appears. dnsmasq itself is now clean.
- `192.168.1.159` → A record still OK.

![no-hosts and /backup](screenshots/14-no-hosts-backup.png)

To see only what dnsmasq answers, ask it directly:

```bash
dig +short -x 192.168.1.159 @127.0.0.1
```

Real output: only `mail02.lab.example.com.` → the PTR record is exactly right.

![PTR asked directly to dnsmasq](screenshots/15-ptr-check-dnsmasq.png)

> Note: `/backup` is on the same virtual disk as the server. That is fine for practice. A real backup must be on another disk or another machine, because if the disk dies, the backup dies with it. See `../../07-backup-restore/`.

---

## Step 10: Snapshot

> **In simple words (example):** A **snapshot** is a **save point in a video game**. Before a hard level (installing Zimbra), you save. If you die (the install breaks), you load the save and try again in seconds, instead of starting the whole game (reinstalling Ubuntu) from zero.
> 
> **Current State (changed)** = you kept playing after the save. Anything done after the save point is **not** in it.

### Basic terms

| Term | What it means | Why it matters |
|---|---|---|
| **Snapshot** | A saved copy of the whole VM (disk + settings) at one moment. You can go back to it in seconds. | Before a risky change (like installing Zimbra), take a snapshot. If the install breaks, restore and try again instead of reinstalling Ubuntu. |
| **Current State (changed)** | VirtualBox shows this under a snapshot when the VM was changed after the snapshot was taken. | Means there is work that the snapshot does **not** contain. |

### What was done (real)
VirtualBox → `mail02-ubuntu` → **Snapshots** → **Take** → name **`01-base-clean`**. Taken at **2026-12-13 00:59 (+06)**, with the VM powered off.

That was **after** Steps 1 to 6 (OS, hostname, static IP, upgrade, firewall) and **before** Step 7 (dnsmasq started at 01:05). So `01-base-clean` does not contain the lab DNS, PTR or `/backup`. The `Current State (changed)` line in the screenshot confirms this.

**Decision (Rafat, 2026-12-13):** no extra snapshot. `01-base-clean` stays the restore point; after a restore, redo Steps 7 to 9 (dnsmasq, PTR, `/backup`).

![Snapshot 01-base-clean](screenshots/16-virtualbox-snapshot.png)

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

![Kali reachability test](screenshots/17-kali-reachability.png)

**Result for checklist item 9: done for prerequisites.** From outside (Kali), the server is reachable and the firewall lets traffic through to the right ports.

**The other half (moved to `02-deployment/`):** after a platform is installed, from Kali:

| Check | Command | Expected |
|---|---|---|
| Mail ports open | `nc -vz 192.168.1.159 25 465 587 993 995 443` | every port `open` |
| SMTP greeting (banner) | `nc 192.168.1.159 25` | a line starting with `220 ... ESMTP` |
| Full health check | `./scripts/mail-diag.sh lab.example.com <fqdn>` | ports open, TLS certificates shown |

**Done ✅ (2026-12-14, after Carbonio install):** from Kali all mail ports (25, 465, 587, 143, 993, 110, 995, 443, 6071) are `open`, port 80 is refused (HTTPS only, expected), and the banner is `220 mail02.lab.example.com ESMTP Postfix`. Details and screenshot: [Carbonio Step 13](../../02-deployment/ubuntu/carbonio/README.md#step-13-external-port-check-from-kali).

---

## Known issues / notes
| Issue | Cause | Fix / note |
|---|---|---|
| `sudo: unable to resolve host` after renaming | New hostname not in `/etc/hosts` | Add `IP FQDN short` to `/etc/hosts` |
| dnsmasq fails: port 53 already in use | `systemd-resolved` stub on `127.0.0.53:53` | `listen-address=127.0.0.1,<IP>` + `bind-interfaces` |
| `dig -x` without `@127.0.0.1` also returns `mail02.` | systemd-resolved also answers from `/etc/hosts` | Query dnsmasq directly to check the real PTR |
| Ubuntu installer gives `/` only half the disk | Default guided LVM layout | `lvextend -l +100%FREE` + `resize2fs` (Step 5.4) |
| `Temporary failure in name resolution` after `netplan apply` | systemd-resolved had not picked up the new DNS servers | `sudo systemctl restart systemd-resolved` (Step 5.3) |
| dnsmasq listens on port 53 | | Zimbra and Carbonio can run their own DNS cache on port 53. Decide before install which one keeps the port. |
| `/backup` is on the same virtual disk | | Practice only. A real backup must be on another disk or host (see `../../07-backup-restore/`). |

## Lessons learned
> **Fill in.**
