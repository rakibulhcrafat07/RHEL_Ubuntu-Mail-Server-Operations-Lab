# TLS Certificates

## Objective
Issue, deploy, renew and monitor certificates for the mail FQDN.

## Procedure
> **Fill in:** the exact procedure per platform (CA used, commands, restart steps).

| Platform | Method used | Renewal | Notes |
|---|---|---|---|
| Zimbra | | | |
| Carbonio | | | |
| Stalwart | | | |

## Verification

```bash
# Expiry of all mail endpoints
./scripts/cert-expiry-check.sh mail.example.com:443 mail.example.com:993 mail.example.com:465

# Full chain on SMTP submission
openssl s_client -starttls smtp -connect mail.example.com:587 -servername mail.example.com </dev/null

# Full chain on IMAPS
openssl s_client -connect mail.example.com:993 -servername mail.example.com </dev/null
```

## Monitoring
Run `cert-expiry-check.sh` from cron and alert at 30 / 14 / 7 days:

```cron
0 6 * * * /opt/mail-lab/scripts/cert-expiry-check.sh mail.example.com:443 mail.example.com:993 | mail -s "cert expiry" admin@example.com
```

## Troubleshooting
See `../09-troubleshooting/06-cert-expired-or-invalid.md`.
