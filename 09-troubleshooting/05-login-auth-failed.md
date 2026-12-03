# Login / Authentication Failed

## Symptom
Webmail, IMAP or SMTP authentication rejected.

## Diagnosis

```bash
# Account state (Zimbra; Carbonio: carbonio prov)
zmprov ga user1@example.com zimbraAccountStatus zimbraPasswordMustChange
zmprov ga user1@example.com | grep -i -E 'lockout|passwordmodified'

# Logs: look for the user and source IP
grep -i "user1@example.com" /opt/zimbra/log/mailbox.log | tail -30      # Carbonio: /opt/zextras/log/
grep -i "user1@example.com" /opt/zimbra/log/audit.log | tail -30

# IMAP TLS login test
openssl s_client -connect mail.example.com:993 -servername mail.example.com </dev/null
```

| Finding | Cause | Fix |
|---|---|---|
| `zimbraAccountStatus: locked` / `lockout` | Admin lock or too many failures | Investigate source IP, then set `active` |
| `closed` | Account closed | Reactivate only if intended |
| Password expired / must change | Policy | User changes password in webmail |
| Correct password still fails in client | Wrong username format | Use the full email address |
| Fails from one network only | fail2ban / firewall block | `fail2ban-client status`, unban if legitimate |
| TLS or certificate error | Cert issue | `06-cert-expired-or-invalid.md` |

```bash
zmprov ma user1@example.com zimbraAccountStatus active
zmprov sp user1@example.com '<new-temporary-password>'
```

## Verification
User logs in to webmail and an IMAP client.

## Real cases
> **Fill in.**

## RHCSA skills practiced
User and group management, journald, time sync. See `10-rhcsa-practice/` Tasks 5, 8, 10.
