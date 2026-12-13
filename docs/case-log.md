# Case Log (sanitized)

| Date | Platform | Category | Symptom | Root cause | Fix | Runbook |
|---|---|---|---|---|---|---|
| 2026-12-12 | Ubuntu 22.04 (mail02) | Prerequisites | `sudo: unable to resolve host` after renaming | New FQDN not in `/etc/hosts`; installer's `127.0.1.1` line | Removed `127.0.1.1` line, added `IP FQDN short` | `01-prerequisites/ubuntu/` Step 4–5 |
| 2026-12-12 | Ubuntu 22.04 (mail02) | Network | `Temporary failure in name resolution` after `netplan apply` | systemd-resolved kept old DNS servers | `systemctl restart systemd-resolved` | `01-prerequisites/ubuntu/` Step 5.3 |
| 2026-12-12 | Ubuntu 22.04 (mail02) | Storage | `/` only 38 GB of 80 GB | Installer's default LVM layout | `lvextend -l +100%FREE` + `resize2fs` | `01-prerequisites/ubuntu/` Step 5.4 |
| 2026-12-13 | Ubuntu 22.04 (mail02) | DNS | dnsmasq: port 53 already in use | systemd-resolved stub on 127.0.0.53:53 | `listen-address` + `bind-interfaces` | `01-prerequisites/ubuntu/` Step 7 |
| 2026-12-13 | RHEL 9.9 (mail01) | Prerequisites | Host name `mail.lab.example.com` | Typo in installer | `hostnamectl set-hostname mail01.lab.example.com` | `01-prerequisites/rhel/` Step 5 |
| 2026-12-14 | Carbonio 26.9.3 (mail02) | Deployment | ws-collaboration and videoserver stuck `activating` | RabbitMQ `invalid credentials`: Consul password ≠ RabbitMQ password (desync after install timeout); `rabbitmqctl` crashes with "OS monotonic time stepped backwards" (VM clock) | Unresolved, stopped by choice | `02-deployment/ubuntu/carbonio/` Step 6 |
| 2026-12-14 | Carbonio 26.9.3 (mail02) | Firewall | Admin panel 6071 timed out | No ufw rule for 6071 | `ufw allow 6071/tcp` | `02-deployment/ubuntu/carbonio/` Step 8 |
