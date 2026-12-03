# RHCSA Practice on Mail-Server Tasks

## Objective
Practice RHCSA objectives on the exact tasks a mail platform needs. Do each task on the RHEL lab VM, save the commands and output, add a screenshot to `screenshots/`.

## Mapping

| # | RHCSA area | Mail-server task | Related folder |
|---|---|---|---|
| 0 | Networking, hostname | FQDN and static IP before install | `01-prerequisites/` |
| 1 | LVM, XFS, fstab | Dedicated mail-store volume, online resize | `09-troubleshooting/07-disk-full-mailstore.md` |
| 2 | Swap | Swap volume for the mail server | `09-troubleshooting/08-service-down.md` |
| 3 | SELinux | Context, port label, boolean, denial analysis | `09-troubleshooting/08-service-down.md` |
| 4 | firewalld | Mail ports, restricted admin port | `01-prerequisites/` |
| 5 | Users, groups, sudo, ACL, SGID | Mail admin team and shared directory | `06-security-hardening/` |
| 6 | systemd units and timers | Scheduled queue report | `08-monitoring-logging/` |
| 7 | cron, at | Certificate expiry check | `04-tls-certificates/` |
| 8 | chrony | Time sync for TLS and DKIM | `01-prerequisites/` |
| 9 | Podman | Monitoring container as a systemd service | `08-monitoring-logging/` |
| 10 | journald | Persistent logs, per-unit queries | `08-monitoring-logging/` |
| 11 | Boot and recovery | Root password reset, fstab error | `09-troubleshooting/` |

Status: `[ ]` not done, `[x]` done with evidence.

---

## Task 0: Hostname and network
- [ ] Done

```bash
hostnamectl set-hostname mail.lab.example.com
nmcli con show
nmcli con mod <con-name> ipv4.method manual ipv4.addresses 192.168.100.20/24 \
      ipv4.gateway 192.168.100.1 ipv4.dns 192.168.100.1
nmcli con up <con-name>
```
Verify: `hostname -f`, `ip -br a`, `ping -c2 192.168.100.1`

## Task 1: Mail-store volume (LVM + XFS + fstab) and online resize
- [ ] Done (spare disk `/dev/sdb` assumed)

```bash
pvcreate /dev/sdb
vgcreate vg_mail /dev/sdb
lvcreate -n lv_store -L 10G vg_mail
mkfs.xfs /dev/vg_mail/lv_store
mkdir -p /srv/mailstore
blkid /dev/vg_mail/lv_store                       # copy the UUID
echo 'UUID=<uuid>  /srv/mailstore  xfs  defaults  0 0' >> /etc/fstab
mount -a
lvextend -r -L +2G /dev/vg_mail/lv_store          # grow volume and filesystem online
```
Verify: `lsblk`, `df -h /srv/mailstore`, `findmnt --verify`

## Task 2: Swap on LVM
- [ ] Done

```bash
lvcreate -n lv_swap -L 2G vg_mail
mkswap /dev/vg_mail/lv_swap
echo '/dev/vg_mail/lv_swap  none  swap  defaults  0 0' >> /etc/fstab
swapon -a
```
Verify: `swapon --show`, `free -h`

## Task 3: SELinux
- [ ] Done

```bash
dnf install -y policycoreutils-python-utils
getenforce

# 3a. file context for a custom web root
mkdir -p /srv/webmail
semanage fcontext -a -t httpd_sys_content_t "/srv/webmail(/.*)?"
restorecon -Rv /srv/webmail
ls -dZ /srv/webmail

# 3b. label a non-standard SMTP port
semanage port -a -t smtp_port_t -p tcp 2525
semanage port -l | grep smtp_port_t

# 3c. boolean
getsebool httpd_can_sendmail
setsebool -P httpd_can_sendmail on

# 3d. read a denial
ausearch -m avc -ts recent
```
Drill: create a file in the wrong location, trigger a denial, find it with `ausearch`, fix with `restorecon` or `semanage`, record root cause and fix.

## Task 4: firewalld
- [ ] Done

```bash
firewall-cmd --get-services | tr ' ' '\n' | grep -E '^(smtp|smtps|smtp-submission|imaps|https)$'
firewall-cmd --permanent --add-service=smtp --add-service=smtps \
             --add-service=smtp-submission --add-service=imaps --add-service=https
# admin interface only from the management subnet (Zimbra admin console default: 7071)
firewall-cmd --permanent --add-rich-rule='rule family="ipv4" source address="192.168.100.0/24" port port="7071" protocol="tcp" accept'
firewall-cmd --reload
firewall-cmd --list-all
```
Verify from another host: `./scripts/mail-diag.sh <domain> <mail-host>`

## Task 5: Users, groups, sudo, ACL, SGID
- [ ] Done

```bash
groupadd mailadmins
useradd -m -G mailadmins mailop1
passwd mailop1

mkdir -p /srv/mail-docs
chgrp mailadmins /srv/mail-docs
chmod 2770 /srv/mail-docs                       # SGID: new files inherit the group
setfacl -m g:mailadmins:rwx /srv/mail-docs
setfacl -d -m g:mailadmins:rwx /srv/mail-docs   # default ACL for new files
getfacl /srv/mail-docs

visudo -f /etc/sudoers.d/mailadmins
#   %mailadmins ALL=(root) /usr/bin/journalctl, /usr/bin/systemctl status *
```
Verify: `sudo -l -U mailop1`, create a file as `mailop1` and check group and ACL.

## Task 6: systemd service and timer (queue report)
- [ ] Done (copy the repo to `/opt/mail-lab/`)

`/etc/systemd/system/mail-queue-report.service`
```ini
[Unit]
Description=Mail queue report

[Service]
Type=oneshot
Environment=POSTQUEUE=/opt/zimbra/common/sbin/postqueue
ExecStart=/opt/mail-lab/scripts/queue-report.sh
```

`/etc/systemd/system/mail-queue-report.timer`
```ini
[Unit]
Description=Run mail queue report every 15 minutes

[Timer]
OnCalendar=*:0/15
Persistent=true

[Install]
WantedBy=timers.target
```

```bash
systemctl daemon-reload
systemctl enable --now mail-queue-report.timer
systemctl list-timers | grep mail-queue
journalctl -u mail-queue-report.service -n 20
```
Change `POSTQUEUE` to the path of your platform (see `09-troubleshooting/03-queue-stuck-deferred.md`).

## Task 7: cron and at
- [ ] Done

```bash
crontab -e
#   0 6 * * *  /opt/mail-lab/scripts/cert-expiry-check.sh mail.example.com:443 mail.example.com:993 >> /var/log/cert-check.log 2>&1
crontab -l

echo '/opt/mail-lab/scripts/mail-diag.sh example.com' | at now + 5 minutes
atq
```

## Task 8: chrony
- [ ] Done

```bash
systemctl enable --now chronyd
chronyc sources -v
chronyc tracking
timedatectl
```
Why it matters: TLS validity checks and DKIM signature timestamps depend on correct time.

## Task 9: Podman monitoring container as a systemd user service
- [ ] Done

```bash
podman run -d --name uptime-kuma -p 3001:3001 -v kuma-data:/app/data docker.io/louislam/uptime-kuma:1
podman ps

podman generate systemd --new --files --name uptime-kuma
podman rm -f uptime-kuma                         # the unit recreates it (--new)
mkdir -p ~/.config/systemd/user
mv container-uptime-kuma.service ~/.config/systemd/user/
systemctl --user daemon-reload
systemctl --user enable --now container-uptime-kuma.service
loginctl enable-linger "$USER"                   # keep it running after logout
```
Verify: `systemctl --user status container-uptime-kuma.service`, browse to `http://<host>:3001` (open the port in firewalld if needed).
Add monitors for the mail ports and the webmail URL.

## Task 10: journald
- [ ] Done

```bash
mkdir -p /var/log/journal
systemctl restart systemd-journald
journalctl --disk-usage
journalctl -u chronyd --since "1 hour ago"
journalctl -p err -b
```

## Task 11: Recovery drills
- [ ] Root password reset
- [ ] Broken `/etc/fstab` entry recovery

Root password reset (RHEL 8/9):
1. At the GRUB menu press `e`, append `rd.break` to the `linux` line, press `Ctrl+x`.
2. In the emergency shell:
```bash
mount -o remount,rw /sysroot
chroot /sysroot
passwd root
touch /.autorelabel
exit
exit
```
Broken fstab: boot to emergency mode, `mount -o remount,rw /`, fix or comment the entry, `mount -a`, reboot.

Document each drill as a runbook in `09-troubleshooting/` using `templates/runbook-template.md`.

## Lessons learned
> **Fill in.**
