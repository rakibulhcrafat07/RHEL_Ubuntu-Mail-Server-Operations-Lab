# Architecture

Lab topology (real). Both VMs run on one Windows PC in VirtualBox with bridged networking, so they sit on the home LAN like separate machines.

```mermaid
flowchart LR
  Internet((Internet)) --- R[Home router<br/>192.168.1.1]
  R --- HOST[Windows PC<br/>VirtualBox host<br/>192.168.1.129]
  R --- M1[mail01-rhel9<br/>RHEL 9.9<br/>192.168.1.126]
  R --- M2[mail02-ubuntu<br/>Ubuntu 22.04.5<br/>Carbonio CE<br/>192.168.1.159]
  R --- K[Kali VM<br/>test client<br/>192.168.1.198]
  M1 --> D1[(dnsmasq<br/>lab DNS)]
  M2 --> D2[(dnsmasq<br/>lab DNS)]
  M1 -.backup.-> B1[(/backup)]
  M2 -.backup.-> B2[(/backup)]
```

## Environment table

| Item | mail01 | mail02 |
|---|---|---|
| Platform | None (RHCSA practice) | Carbonio CE 26.9.3 |
| OS | RHEL 9.9, kernel 5.14.0-741.35.1.el9_9 | Ubuntu 22.04.5 LTS, kernel 5.15.0-208 |
| FQDN | `mail01.lab.example.com` | `mail02.lab.example.com` |
| IP (lab) | `192.168.1.126/24`, gw `192.168.1.1` | `192.168.1.159/24`, gw `192.168.1.1` |
| Firewall | firewalld | ufw |
| MAC security | SELinux Enforcing | AppArmor enforce |
| Lab DNS | dnsmasq (A, MX, PTR) | dnsmasq (A, MX, PTR) |
| Mail store | On `/` (48 GB xfs, 46 GB free) | On `/` (77 GB ext4, 66 GB free) |
| Backup target | `/backup` (same disk, lab only) | `/backup` (same disk, lab only) |
| Snapshot | `01-prereq-done` | `01-base-clean` (restore point; redo dnsmasq steps after restore) |

Details: [`01-prerequisites/rhel/`](../01-prerequisites/rhel/README.md), [`01-prerequisites/ubuntu/`](../01-prerequisites/ubuntu/README.md).
