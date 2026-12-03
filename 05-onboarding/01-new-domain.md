# New Domain Onboarding

## Objective
Add a domain to the mail platform with working DNS, DKIM and test mail.

## Steps

1. **DNS (customer or your zone):** MX, SPF, DMARC (see `03-dns-and-deliverability/`).
2. **Create the domain**

   | Platform | Command (run as the service user) |
   |---|---|
   | Zimbra | `zmprov cd example.com` |
   | Carbonio | `carbonio prov cd example.com` |
   | Stalwart | Add the domain in the admin interface or configuration (document your method here) |

3. **Generate DKIM** (Zimbra/Carbonio ship `zmdkimkeyutil`; Carbonio path is under `/opt/zextras`):

   ```bash
   /opt/zimbra/libexec/zmdkimkeyutil -a -d example.com
   ```

   Publish the printed selector and public key as the TXT record `<selector>._domainkey.example.com`.
4. **Create the first mailbox** (`02-new-user.md`).
5. **Test** send / receive / headers (spf, dkim, dmarc = pass).

## Verification

```bash
DKIM_SELECTOR=<selector> ./scripts/mail-diag.sh example.com mail.example.com
```

## Rollback
Remove the MX change at DNS first, then delete the domain only after mailboxes are exported.

## Lessons learned
> **Fill in.**
