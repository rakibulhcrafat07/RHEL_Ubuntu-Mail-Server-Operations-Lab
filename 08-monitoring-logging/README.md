# Monitoring and Logging

## What to watch

| Check | Threshold (adjust) | How |
|---|---|---|
| Mail store disk usage | warn 80 %, critical 90 % | `df -h` |
| Queue size | warn 100, critical 500 | `scripts/queue-report.sh` |
| Certificate expiry | warn 30 d, critical 7 d | `scripts/cert-expiry-check.sh` |
| Service state | any down | `systemctl`, platform status command |
| Auth failures | spike vs. baseline | mail log + Wazuh |
| Outbound volume per account | spike vs. baseline | queue report, logs |
| Time offset | > 1 s | `chronyc tracking` |

## Log locations
> **Fill in the paths confirmed on your servers.**

| Platform | Mail log | Application log | Audit log |
|---|---|---|---|
| Zimbra | | | |
| Carbonio | | | |
| Stalwart | | | |

## Scheduled checks

```cron
*/15 * * * * /opt/mail-lab/scripts/queue-report.sh >> /var/log/mail-queue-report.log 2>&1
0 6 * * *    /opt/mail-lab/scripts/cert-expiry-check.sh mail.example.com:443 mail.example.com:993
```

## SIEM
- [ ] Wazuh agent installed on the mail server
- [ ] Mail and auth logs collected
- [ ] Alerts defined: auth-failure burst, queue growth, service stop, certificate expiry

## Lessons learned
> **Fill in.**
