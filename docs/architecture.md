# Architecture

> **Fill in:** replace the diagram with your lab/sanitized topology.

```mermaid
flowchart LR
  Internet((Internet)) --> FW[Firewall / NAT]
  FW -->|25, 465, 587, 143, 993, 443| MAIL[Mail server<br/>mail.example.com]
  MAIL --> STORE[(Mail store volume)]
  MAIL --> DNS[DNS<br/>MX / SPF / DKIM / DMARC / PTR]
  MAIL -.logs.-> SIEM[Wazuh / log server]
  MAIL -.backup.-> BK[(Backup target)]
  CLIENT[Mail clients / Webmail] --> FW
```

## Environment table

| Item | Value |
|---|---|
| Platform | Zimbra / Carbonio / Stalwart |
| Version | |
| OS | |
| FQDN | mail.example.com |
| IP (lab) | 192.168.100.x |
| Mail store path / volume | |
| Backup target | |
