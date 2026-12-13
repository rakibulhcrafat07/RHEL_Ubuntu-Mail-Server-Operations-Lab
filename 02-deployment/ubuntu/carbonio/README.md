# Carbonio CE on Ubuntu (mail02)

Server: `mail02.lab.example.com` (`192.168.1.159`), Ubuntu 22.04.5 LTS, VirtualBox lab.
Installed: **2026-12-14** (Asia/Dhaka). Carbonio CE version: **26.9.3**.

**Status: final. Carbonio is complete for mail: every mail test passed ✅. Chat/video is unresolved ⚠️: the cause was found, and work was stopped by choice (see Step 6 and the [troubleshooting log](#chatvideo-troubleshooting-log-unresolved)).**

| Part | Status |
|---|---|
| Install finished, all 13 core services `Running` | ✅ |
| Admin panel (port 6071) login | ✅ |
| Webmail login, user1 → user2 test mail delivered | ✅ |
| Domain settings (HTTPS, port 443, Dhaka time zone, default COS) | ✅ (Step 12) |
| External port check from Kali | ✅ (Step 13) |
| Mail client (Thunderbird on Windows): IMAP 993 + SMTP 587 | ✅ (Step 14) |
| Workstream Collaboration (chat) and Video Server | ⚠️ unresolved, stopped by choice: RabbitMQ password mismatch, see [troubleshooting log](#chatvideo-troubleshooting-log-unresolved) |

This file has two parts:
1. **[Part A: Theory](#part-a-theory)**: the basic ideas behind a mail server, in plain words, with simple examples.
2. **[Part B: Install, step by step](#part-b-install-step-by-step)**: what was really done on mail02, with real output and screenshots.

All screenshots are in [`screenshots/`](screenshots/). Passwords and personal details are greyed out. No real password is written in this file.

---

# Part A: Theory

## A1. Ubuntu vs RHEL: the same job, different tools

Both are Linux. They do the same things, but with different tools. Think of two cars from two companies: both have a wheel, brakes and a horn, but the buttons are in different places.

| Job | Ubuntu | RHEL | Plain meaning |
|---|---|---|---|
| Install software | `apt` | `dnf` | The app store of the server. |
| Account needed? | No | Yes, register with Red Hat first | RHEL needs a (free) account before `dnf` can download anything. |
| Fixed IP address | netplan (YAML file in `/etc/netplan/`) | `nmcli` (NetworkManager) | Where you tell the server its address. |
| Clock sync | `systemd-timesyncd` | `chronyd` | Keeps the time correct. |
| Firewall | `ufw` | `firewalld` | The guard at the door. |
| Extra security layer | AppArmor | SELinux | Locks each program into its own room. |
| `/etc/hosts` trap | Installer adds `127.0.1.1 <name>`: remove it | No such line | The server must find its own name at its real IP. |
| Default disk layout | `/` gets only half the disk (ext4) | `/` plus a separate `/home` (XFS) | ext4 can grow and shrink. XFS can grow but **never shrink**. |
| Port 53 (DNS) | Already used by `systemd-resolved` on `127.0.0.53` | Free | On Ubuntu, a second DNS server must use `bind-interfaces` to avoid a clash. |

### About AppArmor and SELinux
- **What they do:** each program gets a "room" with a list of what it may touch. If a hacker takes over the web server, the hacker is stuck inside the web server's room and cannot read, for example, the mail files.
- **Example:** a hotel key card. Your card opens your room and the gym, nothing else.
- **What they do NOT do:** they do not stop an attacker from moving to **other machines** on the network (this is called *lateral movement*). That is the job of the firewall, network separation and good passwords.

### About port 53 and `bind-interfaces`
- Port 53 is the DNS port. Only one program can sit on one address + port.
- On Ubuntu, `systemd-resolved` already sits on `127.0.0.53:53`.
- `bind-interfaces` tells dnsmasq: "only sit on the addresses I list" (`127.0.0.1` and the server IP). Now both programs fit.
- **Example:** two shopkeepers, one counter. Give each one their own counter.

## A2. YAML in 1 minute

YAML is a simple text format for settings (netplan uses it).

```yaml
network:            # a section
  version: 2        # key: value
  ethernets:
    enp0s3:         # 2 spaces deeper = "inside" enp0s3
      dhcp4: false
      addresses: [192.168.1.159/24]   # a list
```

Rules:
- **Spaces show the structure.** 2 spaces deeper = "belongs to the line above".
- **Never use the Tab key.** Only spaces.
- `key: value` needs a space after the colon.
- One wrong space can break the network config. Use `sudo netplan try`: it undoes the change if you lose the connection.

## A3. The three mail programs: MUA, MTA, MDA

| Short name | Full name | Plain meaning | Example |
|---|---|---|---|
| **MUA** | Mail User Agent | The app **you** use to read and write mail. | Outlook, Thunderbird, phone mail app, Carbonio webmail |
| **MTA** | Mail Transfer Agent | The **post truck**. Carries mail from server to server. | Postfix (inside Carbonio) |
| **MDA** | Mail Delivery Agent | The **letterbox**. Puts mail into the user's mailbox and lets the MUA read it. | Carbonio mailbox service (IMAP/POP3) |

## A4. Mail ports

A port is a door number on the server. Each door is for one kind of visitor.

| Port | Name | Direction | Who uses it | Encryption |
|---|---|---|---|---|
| **25** | SMTP | In **and** out | Server ↔ server (MTA to MTA). Other servers deliver to you here; you deliver to them on their 25. | STARTTLS (optional) |
| **587** | Submission | In | Your mail app **sends** mail. Login required. | STARTTLS |
| **465** | SMTPS | In | Your mail app **sends** mail. Login required. | Implicit TLS (encrypted from the first byte) |
| **143** | IMAP | In | Your mail app **reads** mail (stays on server). | STARTTLS |
| **993** | IMAPS | In | Same as 143. | Implicit TLS |
| **110** | POP3 | In | Your mail app **downloads** mail. | STARTTLS |
| **995** | POP3S | In | Same as 110. | Implicit TLS |
| **80 / 443** | HTTP / HTTPS | In | Webmail, and Let's Encrypt checks. | 443 = TLS |
| **6071** | Carbonio admin | In | Admin panel. Allow only from the admin network. | TLS |
| **22** | SSH | In | Your admin login to the server. | Always encrypted |
| **53** | DNS | Out (and in for our lab DNS) | Looking up names (MX, A, PTR). | No |

Simple rule:
- **Users** send on **587/465** (with a password).
- **Servers** talk to each other on **25** (no user password).
- **Users** read on **993** (IMAP) or **995** (POP3).

## A5. IMAP vs POP3

| | IMAP (143/993) | POP3 (110/995) |
|---|---|---|
| Where mail lives | On the server | Downloaded to one device, often deleted from server |
| Many devices (phone + PC) | All see the same mail and folders | Each device gets its own copy, folders do not sync |
| Example | Reading your letters **at the post office**, from any branch | Taking your letters **home** |
| Use today | Almost always IMAP | Old setups, slow links |

## A6. SSL/TLS vs STARTTLS

Both encrypt the connection. The difference is **when** encryption starts.

| | Implicit TLS ("SSL/TLS") | STARTTLS |
|---|---|---|
| How it starts | Encrypted from the **first byte** | Starts plain, then the client says `STARTTLS` and both switch to encryption |
| Ports | 465, 993, 995 | 587, 143, 110, 25 |
| Example | You enter a room that is soundproof from the start | You enter a normal room, then close the soundproof door before talking |
| In Outlook settings | "SSL/TLS" | "STARTTLS" |

Note: "SSL" is the old name. Today it is always TLS, but many apps still show "SSL".

## A7. Why the incoming and outgoing server are the same host

In Outlook you fill in an **incoming** server (IMAP) and an **outgoing** server (SMTP). With Carbonio, both are `mail02.lab.example.com`, because one machine runs all parts: the MTA (Postfix, sending), the mailbox (IMAP/POP3, reading) and the webmail. Big companies sometimes split them; a small server does not need to.

**Example:** one post office building with two counters: one for sending letters, one for collecting them.

## A8. DNS records for mail: MX, A, PTR

| Record | Question it answers | Lab value | Example |
|---|---|---|---|
| **MX** | "Which server takes mail for `lab.example.com`?" | `10 mail02.lab.example.com` | The company notice: "send all our letters to the mailroom". |
| **A** | "What is the IP of `mail02.lab.example.com`?" | `192.168.1.159` | The street address of the mailroom. |
| **PTR** | "Which name belongs to IP `192.168.1.159`?" | `mail02.lab.example.com` | Caller ID. Receivers check it to spot fake senders. |

## A9. The full journey of one email

**Sending** (user1 in Outlook → friend@gmail.com):

1. Outlook connects to `mail02.lab.example.com` on **587**, says `STARTTLS`, logs in with user1's password.
2. Postfix (the MTA in Carbonio) accepts the mail.
3. Postfix asks DNS: **MX** of `gmail.com`? → gets Gmail's mail server names.
4. Postfix asks DNS: **A** record of that name? → gets an IP.
5. Postfix connects to that IP on **25** and hands over the mail.
6. Gmail checks our **PTR**, SPF, DKIM (see `03-dns-and-deliverability/`), then accepts or rejects.

**Receiving** (friend replies):

1. Gmail asks DNS: **MX** of `lab.example.com`? → `mail02.lab.example.com` → **A** → `192.168.1.159`.
2. Gmail connects to our server on **25**.
3. Postfix accepts, checks for spam and viruses (amavis, antispam, antivirus).
4. The mailbox service stores it in user1's mailbox.
5. Outlook reads it on **993** (IMAP).

> In this lab there is no public domain, so steps with Gmail cannot happen yet. Internal mail (user1 → user2) works fully.

## A10. Example Outlook / Thunderbird settings

| Setting | Value |
|---|---|
| Email | `user1@lab.example.com` |
| Username | `user1@lab.example.com` (full address) |
| Incoming (IMAP) | `mail02.lab.example.com`, port **993**, **SSL/TLS** |
| Outgoing (SMTP) | `mail02.lab.example.com`, port **587**, **STARTTLS**, "requires authentication" ✔ |
| Password | the user's password |

The client must be able to resolve `mail02.lab.example.com` (lab DNS or a hosts entry), and it will warn about the certificate until a real one is installed (`04-tls-certificates/`).

## A11. VirtualBox RAM and why Carbonio needs 16 GB

- **VirtualBox gives RAM on demand.** Setting 16 GB does not take 16 GB from Windows at once. The VM takes memory as it uses it. But if the VM really uses it all, Windows can run short.
- **Example:** a credit card limit. A 16 GB limit does not mean you spent 16 GB.
- **Why Carbonio needs a lot:** it runs many big programs at once: Java mailbox service, LDAP directory, Postfix, amavis + ClamAV antivirus, spam filter, PostgreSQL, nginx proxy, message broker, chat, video. ClamAV and Java alone take several GB.
- **Vendor minimum: 16 GB RAM, 4 CPU cores.** With 8 GB the install can fail or services can crash.
- **Our host has ~28 GB**, so 16 GB for the VM still leaves ~12 GB for Windows.

---

# Part B: Install, step by step

## Environment

| Item | Value |
|---|---|
| VM | `mail02-ubuntu` |
| OS | Ubuntu 22.04.5 LTS (jammy) |
| FQDN | `mail02.lab.example.com` |
| IP (lab) | `192.168.1.159` |
| vCPU / RAM / disk | 4 / **16 GB** (raised from 8) / 80 GB (`/` 77 GB) |
| Restore point | Snapshot `01-base-clean` |
| Carbonio CE version | 26.9.3 |
| Data path | `/opt/zextras` |
| Admin port | 6071 |
| Install method | Official single-server install script for Ubuntu |

## Pre-install checklist

| Item | Result |
|---|---|
| `01-prerequisites/ubuntu` complete | ✅ |
| RAM raised to 16 GB, 4 CPU | ✅ `free -h` shows 15Gi total |
| Free disk | ✅ 66 GB free on `/` |
| `hostname -f` / `hostname -i` | ✅ FQDN and `192.168.1.159` |
| Ubuntu 22.04 Server (not minimized) | ✅ |
| No IPv6 lines in `/etc/hosts` | ⏳ not checked |
| dnsmasq on port 53 vs Carbonio DNS | ⏳ not checked; `sudo ss -tulnp \| grep ':53'` |

## Step 1: Raise the VM RAM to 16 GB

> **In simple words:** Carbonio is a big program. 8 GB is like a small kitchen for a big wedding. We made the kitchen bigger first.

VM powered off → VirtualBox → `mail02-ubuntu` → Settings → System → Base Memory **16384 MB**. Then start the VM and check:

```bash
free -h          # total memory
nproc            # CPU count
df -h /          # free disk
hostname -f      # FQDN
hostname -i      # IP of the FQDN
```

Real result: `15Gi` total memory, `4` CPUs, `66G` free on `/`, `mail02.lab.example.com`, `192.168.1.159`.

## Step 2: Add the Zextras package repository

> **In simple words:** Ubuntu's normal app store does not sell Carbonio. We add the Zextras shop to the list of shops, and we save the shop's **stamp** (GPG key) so we can check that every package really comes from them.

### Basic terms

| Term | Meaning |
|---|---|
| **Repository (repo)** | A web server full of packages. `apt` downloads from the repos in its list. |
| **`/etc/apt/sources.list.d/`** | Folder with one file per extra repo. |
| **GPG key** | A digital stamp. `apt` refuses packages that are not stamped with a trusted key. |
| **`/etc/apt/keyrings/`** | Folder where the trusted keys are kept. |
| **`jammy`** | Code name of Ubuntu 22.04. The repo must match it. |

### What was done (real)
- Repo file `/etc/apt/sources.list.d/zextras.list` for `jammy`, pointing to `repo.zextras.io`.
- Zextras key saved as `/etc/apt/keyrings/zextras.gpg` (key ID starts `0x5dc7680b`, ends `584a21`).
- `sudo apt update` → the output showed `repo.zextras.io` lines: the new repo works.

Check it yourself:

```bash
cat /etc/apt/sources.list.d/zextras.list
ls -l /etc/apt/keyrings/zextras.gpg
sudo apt update | grep zextras
```

## Step 3: Get and read the install script

The official script comes from the Zextras docs page "Script-based Installation":
<https://docs.zextras.com/carbonio-ce/html/install/script-install.html>. It was saved as `install_carbonio.sh` (90 lines).

> **Good habit:** read a script before running it as root. It runs with full power on your server.

What the script does, in order:

| # | What | Why |
|---|---|---|
| 1 | Reads `HOST`, `DOMAIN`, `IP` from `hostname -f`, `hostname -d`, `hostname -i` | That is why `/etc/hosts` and the FQDN had to be right in `01-prerequisites`. |
| 2 | Adds the PostgreSQL (pgdg) repo | Carbonio stores some data in PostgreSQL. |
| 3 | Installs the Carbonio packages | The main install. Takes the most time. |
| 4 | Runs `carbonio-bootstrap` with an empty `config.conf` | First setup: LDAP, MTA, mailbox, proxy, using default answers. |
| 5 | Makes random secrets with `openssl` (`CONSUL_SECRET`, `POSTGRES_SECRET`) | Passwords for the service-discover (Consul) and PostgreSQL admin. |
| 6 | Runs the DB bootstraps for files, tasks, ws-collaboration, message-dispatcher, preview | Creates the databases each extra service needs. |

## Step 4: Run the installer and save a log

```bash
sudo bash install_carbonio.sh 2>&1 | tee ~/carbonio-install.log
```

| Part | Meaning |
|---|---|
| `sudo bash install_carbonio.sh` | Run the script as root. |
| `2>&1` | Send error messages to the same place as normal messages. |
| `\| tee ~/carbonio-install.log` | Show the output on screen **and** save it to a file, to read later. |

![Install command](screenshots/01-install-command.png)

It took about **30 minutes**.

### How it ended (real)

```text
Job for carbonio-ws-collaboration.service failed because a timeout was exceeded.
Script for Workstream Collaboration terminated with error
Setup script failed, keeping it
The service-discover password is: ********
  You can find it in file /var/lib/service-discover/password.
The PostgreSQL password (DB_ADM_PWD) is: ********
  Please store it in a safe place, otherwise you will need to reset it!
```

- The **core** install worked. Only the **Workstream Collaboration** (chat) setup timed out. "Keeping it" means the setup script was saved to run again later (see Step 6).
- **Two passwords are printed only once.** Save them in a password manager. Never paste them into Git or chat. (They are greyed out in the screenshot.)

![End of install](screenshots/02-install-end-ws-collab-timeout.png)

> **Note:** an older guide used `carbonio-message-dispatcher-migration`. That command does not exist in 26.9.3. The script does `db-bootstrap` instead, and the log shows the message dispatcher setup was successful.

## Step 5: Reboot and check the services

```bash
sudo reboot
sudo su - zextras -c "zmcontrol status"
systemctl is-active carbonio-message-broker carbonio-message-dispatcher carbonio-ws-collaboration carbonio-videoserver
```

| Part | Meaning |
|---|---|
| `su - zextras` | Become the `zextras` user. Carbonio's tools run as this user. |
| `zmcontrol status` | Show every Carbonio core service and whether it runs. |
| `systemctl is-active A B C D` | One line per service: `active`, `activating`, `failed`... |

Real result: **all 13 core services `Running`**:

| Service | What it does |
|---|---|
| amavis | Passes mail through spam and virus checks |
| antispam | Spam filter (SpamAssassin) |
| antivirus | Virus scanner (ClamAV) |
| directory-server | LDAP: list of users, domains, settings |
| mailbox | Stores mail, serves IMAP/POP3 and webmail data |
| memcached | Fast memory cache |
| mta | Postfix: sends and receives mail |
| opendkim | Signs outgoing mail with DKIM |
| proxy | nginx: front door for web, IMAP, POP3 |
| service webapp | The webmail and admin web apps |
| service-discover | Consul: services find each other |
| stats | Collects statistics |
| config service | Central settings |

The 4 extra services: `active`, `activating`, `activating`, `activating` (message-broker, message-dispatcher, ws-collaboration, videoserver).

![zmcontrol status](screenshots/03-zmcontrol-status.png)

## Step 6: Chat and video stuck in "activating" (unresolved) ⚠️

```bash
systemctl status carbonio-ws-collaboration --no-pager | head -15
sudo journalctl -u carbonio-ws-collaboration -n 20 --no-pager
systemctl status carbonio-videoserver --no-pager | head -15
```

Real output (key lines):

```text
carbonio-ws-collaboration.service - Carbonio Workstream Collaboration daemon
   Active: activating (start)
Caused by: com.rabbitmq.client.AuthenticationFailureException: ACCESS_REFUSED -
  Login was refused using authentication mechanism PLAIN.

carbonio-videoserver.service - Zextras Videoserver
   Active: activating (start-pre)
carbonio-message-broker-consul-check: Retry 1/3: Carbonio message broker not ready, retrying in 10 seconds.
```

![ws-collaboration RabbitMQ ACCESS_REFUSED](screenshots/04-ws-collab-rabbitmq-access-refused.png)

### What it means, simply
- The chat service (Java) tries to log in to the **message broker** (RabbitMQ). The broker says **"wrong user or password"** (`ACCESS_REFUSED`).
- The video server waits for the broker check, so it waits too.
- **Example:** the chat app comes to the office with an old key card; the door (RabbitMQ) rejects it.
- **Likely cause:** the Workstream Collaboration setup timed out during install, so its broker user/password was never fully created.

### What was tried (real)
1. `/etc/zextras/pending-setups.d/` still had `611-ws-collaboration` and `621-videoserver` (setups that did not finish).
2. Re-ran the pending setups with the Consul (service-discover) token loaded (token length 36, as expected).
3. Result: the policy was written to Consul, but the service **timed out again**.

**Status: unresolved, stopped by choice.** Mail itself (send, receive, webmail, admin, IMAP/SMTP clients) does not need chat or video. The full investigation is in the [troubleshooting log](#chatvideo-troubleshooting-log-unresolved) near the end of this file.

First ideas (before the deeper look): check the broker log in `/var/log/carbonio/`, check that the RabbitMQ user for ws-collaboration exists, then re-run the setup.

## Step 7: Set the admin password

The default admin account is `zextras@lab.example.com`. Its password was set with Carbonio's provisioning tool:

```bash
sudo su - zextras -c "carbonio prov sp zextras@lab.example.com '<new-password>'"
sudo su - zextras -c "carbonio prov ga zextras@lab.example.com zimbraIsAdminAccount"
```

| Part | Meaning |
|---|---|
| `carbonio prov` | The command-line admin tool ("provisioning"). |
| `sp` | **s**et **p**assword |
| `ga ... zimbraIsAdminAccount` | **g**et **a**ccount, show only this setting |

Real result: `zimbraIsAdminAccount: TRUE`.

> Put the password in single quotes `'...'` so the shell does not change special characters. Never write the real password in docs.

## Step 8: Open the admin port (6071)

First try: the admin panel **timed out**. The firewall had no rule for 6071.

```bash
sudo ufw allow 6071/tcp comment 'Carbonio admin'
sudo ufw status numbered
sudo ss -tlnp | grep -E ':(443|6071) '
```

Real result:
- `Rule added`, `Rule added (v6)`; rules 5 and 10 = `6071/tcp ALLOW IN Anywhere # Carbonio admin`.
- `nginx` listens on `0.0.0.0:443` and `0.0.0.0:6071`.

![ufw 6071 and nginx](screenshots/05-ufw-6071-nginx.png)

> **Lab note:** "Anywhere" is fine in a home lab. On a real server, allow 6071 only from the admin network:
> `sudo ufw allow from 192.168.1.0/24 to any port 6071 proto tcp`

## Step 9: Admin panel login

Open `https://192.168.1.159:6071/carbonioAdmin` in a browser → accept the certificate warning ("Not secure": self-signed certificate, fixed in `04-tls-certificates/`) → log in as `zextras@lab.example.com`.

Real result: **"Welcome Carbonio Admin Community Edition! Version 26.9.3"**, mailstore `mail02.lab.example.com`, core version 26.9.3.

![Admin panel dashboard](screenshots/06-admin-panel-dashboard.png)

### The system accounts (Domains → Accounts)

Before adding users, the list already had 5 accounts. 4 are **system** accounts made by Carbonio. Do not delete them.

| Account | What it is for |
|---|---|
| `galsync.<random>@` | Keeps the **Global Address List** (company address book) in sync. |
| `ham.<random>@` | Users' "not spam" reports go here to **train** the spam filter. |
| `spam.<random>@` | Users' "this is spam" reports go here to **train** the spam filter. |
| `virus-quarantine.<random>@` | Mail with a virus is kept here instead of being delivered. |
| `zextras@` | The admin account (type **Admin**). |

![System accounts](screenshots/07-system-accounts.png)

## Step 10: Create two users

```bash
sudo su - zextras -c "carbonio prov ca user1@lab.example.com '<password>' displayName 'User One'"
sudo su - zextras -c "carbonio prov ca user2@lab.example.com '<password>' displayName 'User Two'"
```

`ca` = **c**reate **a**ccount. `displayName` = the name people see.

## Step 11: Webmail test: user1 sends to user2

1. Open `https://192.168.1.159/` → log in as `user1@lab.example.com`.

   ![Webmail login](screenshots/08-webmail-login.png)

2. user1's inbox is empty, as expected.

   ![user1 inbox](screenshots/09-webmail-inbox.png)

3. In a second browser window, log in as user2. In user1's window: **NEW** → To `user2@lab.example.com`, Subject `Test Mai 1`, body `Hello Rafat!` → **SEND**.

   ![Compose test mail](screenshots/10-send-test-mail.png)

4. Real result: user1's **Sent** folder has the mail; user2's **Inbox** shows **"Test Mai 1" from User One `user1@lab.example.com`, 3:45 AM**. ✅ Internal delivery works.

   ![Test mail delivered](screenshots/11-test-mail-delivered.png)

## Step 12: Domain best-practice settings

Admin panel → **Domains** → `lab.example.com` → **Details** → **General Settings**.

| Setting | Value set | Why |
|---|---|---|
| Public Service Protocol | `https (secure)` | Links that Carbonio makes (in mails, shares) use HTTPS, not plain HTTP. |
| Public Service Host Name | `mail02.lab.example.com` | The name users type to reach the server. |
| Public Service Port | `443` | The normal HTTPS port. |
| Time Zone | `GMT +06:00 Dhaka` | Mail times show in local time. |
| Default Class of Service | `default` | The **COS** is a set of rules for users (mailbox size, features). New users get this one. |

After **Save**: "The change has been saved successfully". ✅

![Domain general settings](screenshots/12-domain-general-settings.png)

Check the same values from the command line (`gd` = **g**et **d**omain):

```bash
sudo su - zextras -c "carbonio prov gd lab.example.com zimbraPublicServiceProtocol zimbraPublicServiceHostname zimbraPublicServicePort zimbraPrefTimeZoneId zimbraDomainDefaultCOSId"
```

Real output:

```text
# name lab.example.com
zimbraPrefTimeZoneId: Asia/Dhaka
zimbraPublicServiceHostname: mail02.lab.example.com
zimbraPublicServicePort: 443
zimbraPublicServiceProtocol: https
```

![Domain settings from CLI](screenshots/13-domain-settings-cli.png)

`zimbraDomainDefaultCOSId` is not printed because it is empty. Empty means: use the built-in COS called `default`. That is what we want.

## Step 13: External port check from Kali

This is the second half of prerequisites item 9: now that mail software runs, check from **another machine** (Kali, `192.168.1.198`) that every mail port really answers.

```bash
sudo nmcli con up "Auto Ethernet"      # bring Kali's network up (DHCP)
U=192.168.1.159
for p in 25 465 587 143 993 110 995 80 443 6071; do nc -vz -w3 $U $p; done
timeout 5 nc $U 25                     # read the SMTP greeting (banner)
```

`nc -vz` = try to connect, do not send data, show the result. `-w3` = wait at most 3 seconds.

Real result:

| Port | What it is | Result |
|---|---|---|
| 25 | SMTP (server to server) | open ✅ |
| 465 | SMTP submission, implicit TLS | open ✅ |
| 587 | SMTP submission, STARTTLS | open ✅ |
| 143 | IMAP | open ✅ |
| 993 | IMAP over TLS | open ✅ |
| 110 | POP3 | open ✅ |
| 995 | POP3 over TLS | open ✅ |
| 80 | HTTP | `Connection refused` (expected: the web proxy is set to HTTPS only) |
| 443 | HTTPS (webmail) | open ✅ |
| 6071 | Admin panel | open ✅ |

SMTP banner:

```text
220 mail02.lab.example.com ESMTP Postfix
```

`220` = "ready". The server says its own full name, which is correct.

The lines `inverse host lookup failed: Unknown host` are harmless: Kali's DNS has no PTR (reverse) record for `192.168.1.159`. Only the lab DNS on mail02 has it.

![Kali port check](screenshots/14-kali-port-check.png)

## Step 14: Mail client test (Thunderbird on Windows)

Goal: prove that a normal mail program (not webmail) can read mail with **IMAP** and send mail with **SMTP**.

Settings used:

| Setting | Value |
|---|---|
| Incoming (IMAP) server | `192.168.1.159`, port **993**, **SSL/TLS** |
| Outgoing (SMTP) server | `192.168.1.159`, port **587**, **STARTTLS** |
| Username | `user1@lab.example.com` (full address, same for both) |
| Authentication | Normal password |

The IP is used because Windows does not use the lab DNS, so it cannot find `mail02.lab.example.com` by name.

What happened (real):

1. Thunderbird's new account screen showed **"failed to find the settings ... Can't find a server"**. The reason is the **self-signed certificate**: the server's certificate is not signed by a trusted company, so the auto check fails. The account was still created (one duplicate account was made by trying again; it can be removed).

   ![IMAP settings](screenshots/15-thunderbird-imap-settings.png)
   ![IMAP 993 SSL/TLS](screenshots/16-thunderbird-imap-993.png)
   ![SMTP 587 STARTTLS](screenshots/17-thunderbird-smtp-587.png)

2. From Windows, `Test-NetConnection 192.168.1.159 -Port 993` returned `True`, so the network path was fine.
3. In **Account Settings → Server Settings**, "Test connection to server" asked to trust the certificate for port 993 → accepted → **"Certificate exception added."** Then Thunderbird asked for the password.

   ![Certificate exception for 993](screenshots/18-thunderbird-cert-exception-993.png)

4. Sent **"Test Mail 2"** from user1 to user2. Thunderbird asked again, this time for port **587** (sending uses a different port, so a separate exception) → **Confirm Security Exception**.

   ![Certificate exception for 587](screenshots/19-thunderbird-cert-exception-587.png)

5. user2's webmail inbox shows **"Test Mail 2" from User One, 4:29 AM**. ✅ Sending by SMTP (587) and reading by IMAP (993) both work.

   ![Test Mail 2 delivered](screenshots/20-test-mail-2-delivered.png)

**In simple words:** the certificate warnings are normal in a lab. A real certificate (Let's Encrypt, in `04-tls-certificates/`) removes them.

**Note about Outlook:** the **new Outlook for Windows** syncs IMAP accounts through Microsoft's cloud, so it cannot reach a server on a private home network like `192.168.1.159`. **Classic Outlook** connects directly and works. That is why Thunderbird was used here.

## Post-install checklist

- [x] Domain `lab.example.com` exists (made by the installer)
- [x] Admin password set, admin login works
- [x] Admin port 6071 open (lab: Anywhere; restrict on real servers)
- [x] Two users created, internal mail works
- [x] Domain best-practice settings: `https`, port `443`, time zone Asia/Dhaka, default COS (Step 12)
- [x] External port check from Kali: all mail ports open, SMTP banner OK (Step 13)
- [x] Mail client test: Thunderbird IMAP 993 + SMTP 587 (Step 14)
- [ ] Fix Workstream Collaboration / Video Server (`ACCESS_REFUSED`) ⚠️ unresolved, stopped by choice (see troubleshooting log)
- [ ] AppArmor checked after install, no denials (`journalctl -k | grep -i apparmor`)
- [ ] TLS certificate installed ([`04-tls-certificates/`](../../../04-tls-certificates/README.md))
- [ ] DKIM key generated and published ([`03-dns-and-deliverability/`](../../../03-dns-and-deliverability/README.md))
- [ ] Backup configured ([`07-backup-restore/`](../../../07-backup-restore/README.md))
- [ ] Monitoring configured ([`08-monitoring-logging/`](../../../08-monitoring-logging/README.md))
- [ ] New snapshot after a working install

## Known issues

| Date | Issue | Cause | Fix / status |
|---|---|---|---|
| 2026-12-14 | Install ends with ws-collaboration timeout | Chat setup could not finish during install | Core works. See Step 6 ⚠️ |
| 2026-12-14 | ws-collaboration and videoserver stuck `activating` | RabbitMQ `ACCESS_REFUSED` for the chat service | Re-ran pending setups with Consul token: timed out again. Root cause: RabbitMQ password mismatch. Unresolved, stopped by choice ⚠️ (troubleshooting log) |
| 2026-12-14 | `carbonio-message-dispatcher-migration` not found | Old guide; command removed in 26.9.3 | Not needed: script runs `db-bootstrap`, dispatcher setup OK |
| 2026-12-14 | Admin panel 6071 timed out | No firewall rule for 6071 | `sudo ufw allow 6071/tcp` |
| 2026-12-14 | Commands lost when pasting many lines | After a `sudo` password prompt (or inside `sudo -i`), the pasted lines were eaten by the prompt | Run `sudo -v` first, or paste one command at a time |
| 2026-12-14 | Thunderbird "Can't find a server" | Self-signed certificate; auto setup does not trust it | Enter settings by hand, add certificate exceptions for 993 and 587 |
| 2026-12-14 | New Outlook cannot add the account | New Outlook syncs IMAP through Microsoft's cloud, which cannot reach a private LAN | Use Thunderbird or classic Outlook |
| 2026-12-14 | Kali could not reach the VMs | Kali used an old static profile | Bridged adapter + DHCP profile "Auto Ethernet" |

## Chat/video troubleshooting log (unresolved)

Final state: **unresolved, stopped by choice** (2026-12-14). The root cause was found, but the fix could not be applied because of a second problem (the VM clock). This lab is now used for learning only.

### 1. Symptom

| Service | State | Key log line |
|---|---|---|
| `carbonio-ws-collaboration` (chat) | `activating`, never `active` | `AuthenticationFailureException: ACCESS_REFUSED - Login was refused using authentication mechanism PLAIN` |
| `carbonio-videoserver` (video) | `activating` | `Carbonio message broker not ready, retrying in 10 seconds` |

The video server only waits for the broker. The chat service is the one being refused.

### 2. Root cause: wrong password between Consul and RabbitMQ

The broker's own log:

```bash
journalctl -u carbonio-message-broker -n 30 --no-pager | grep -iE "refused|auth|user" | tail -10
```

Real output (repeats about every 2 minutes):

```text
rabbitmq-server[6993]: ... [error] <0.5368.0> PLAIN login refused: user 'carbonio-message-broker' - invalid credentials
rabbitmq-server[6993]: ... [error] <0.5643.0> PLAIN login refused: user 'carbonio-message-broker' - invalid credentials
```

**In simple words:**
- Carbonio keeps the broker's username and password in **Consul KV** (a small key/value store inside service-discover).
- RabbitMQ keeps its **own** copy of the user and password.
- Services read the password from Consul and try to log in to RabbitMQ. RabbitMQ says "invalid credentials". So the two copies **do not match**.
- Most likely they got out of sync when the chat setup timed out during the install.

### 3. Reading the password keys from Consul (as root)

As a normal user this fails with `Permission denied` (the credential files are root-only). So run it with `sudo -i`:

```bash
sudo -i
export CONSUL_HTTP_TOKEN=$(cat /var/lib/service-discover/password | gpg --batch --yes --passphrase-fd 0 -qdo - /etc/zextras/service-discover/cluster-credentials.tar.gpg | tar xOf - consul-acl-secret.json | jq .SecretID -r)
echo ${#CONSUL_HTTP_TOKEN}                      # length only, never print the token
consul kv get -recurse carbonio-message-broker/ | sed -E 's/^([^:]*password[^:]*:).*/\1 ***/I'   # hide passwords
```

Real output:

```text
36
carbonio-message-broker/admin/password: ***
carbonio-message-broker/admin/username:carbonio-message-broker-admin
carbonio-message-broker/default/password: ***
carbonio-message-broker/default/username:carbonio-message-broker
```

The token has the right length (36), and Consul has two broker users: `carbonio-message-broker` (normal) and `carbonio-message-broker-admin`.

### 4. Finding and running `rabbitmqctl`

`rabbitmqctl` is RabbitMQ's admin tool. It is **not** on the normal `PATH` (Ubuntu suggests `apt install rabbitmq-server`: do **not** do that, Carbonio has its own copy).

| Finding | Value |
|---|---|
| Tool location | `/opt/zextras/common/lib/rabbitmq/lib/rabbitmq_server-4.2.5/sbin/rabbitmqctl` |
| Broker runs as | user `carbonio-message-broker` (`ps -o user= -C beam.smp`) |
| Needs Erlang `escript` on PATH | `/opt/zextras/common/lib/erlang/erts-15.2.7.6/bin` (otherwise: `/usr/bin/env: 'escript': No such file or directory`) |
| Run from `/tmp`, not `/root` | from `/root` the broker user cannot read the folder: `File operation error: eacces. Target: no_dot_erlang.boot` |

```bash
RMQ=/opt/zextras/common/lib/rabbitmq/lib/rabbitmq_server-4.2.5/sbin/rabbitmqctl
RUSER=$(ps -o user= -C beam.smp | head -1)
EPATH=/opt/zextras/common/lib/erlang/erts-15.2.7.6/bin
cd /tmp
sudo -u $RUSER -H env PATH=$EPATH:$PATH $RMQ list_users
```

### 5. Blocker: the VM clock goes backwards

Every run of `rabbitmqctl` crashed, also with `ERL_FLAGS="+c false"`:

```text
OS monotonic time stepped backwards!
Previous time: 3603728001284
Current time:  3603727996858
Aborted (core dumped)
```

**In simple words:** Erlang (the language RabbitMQ is written in) checks that the computer's clock only moves forward. In this VM the clock sometimes jumps a tiny bit **backwards**, so Erlang stops itself on purpose.

Likely cause: an unstable clock source in the VirtualBox VM (for example VirtualBox running on top of Windows Hyper-V, or TSC problems). This is probably also why the chat/video setup **timed out during the install** in the first place.

### 6. Next steps (only if this is ever resumed)

1. Check the clock source:
   ```bash
   cat /sys/devices/system/clocksource/clocksource0/current_clocksource
   cat /sys/devices/system/clocksource/clocksource0/available_clocksource
   sudo dmesg | grep -i -E "tsc|clocksource"
   ```
2. Switch to a stable clock source, or fix the VirtualBox / Hyper-V TSC setting on the Windows host.
3. When `rabbitmqctl list_users` works, set RabbitMQ's password to the one stored in Consul:
   `rabbitmqctl change_password carbonio-message-broker '<value from Consul>'`
4. Re-run the pending setups `611-ws-collaboration` and `621-videoserver`, then restart both services and check `systemctl status`.

### What this taught
- `ACCESS_REFUSED` on the client side means: **look at the server's log** (here RabbitMQ) to see which user is refused and why.
- Carbonio stores service passwords in Consul. If the install stops half way, Consul and the service can disagree.
- A VM's clock matters: Erlang programs (RabbitMQ) refuse to run when time goes backwards.
- Never print secrets: print only the length of a token, and mask passwords with `sed`.

## Lessons learned
- Check the vendor RAM minimum **before** installing. Carbonio needs 16 GB.
- Read the install script first. It depends on `hostname -f/-d/-i`, so the prerequisites really matter.
- Save the two printed passwords at once. They are shown only one time.
- An install can "fail" in one small part while the main system works. Read the error, check `zmcontrol status`, then decide.
- A self-signed certificate makes mail clients warn. Accept the exception in a lab; use a real certificate in production.
- Test ports from **another machine**, not from the server itself. Only that proves the firewall really allows them.
- When pasting many commands, make sure `sudo` already has your password (`sudo -v`), or paste one by one.
