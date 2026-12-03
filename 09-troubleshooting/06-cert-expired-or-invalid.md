# Certificate Expired or Invalid

## Symptom
Clients show a certificate warning, or server-to-server TLS fails.

## Diagnosis

```bash
./scripts/cert-expiry-check.sh mail.example.com:443 mail.example.com:993 mail.example.com:465
echo | openssl s_client -connect mail.example.com:443 -servername mail.example.com 2>/dev/null | openssl x509 -noout -subject -issuer -dates -ext subjectAltName
openssl s_client -connect mail.example.com:993 -servername mail.example.com -showcerts </dev/null
```

| Finding | Cause | Fix |
|---|---|---|
| `notAfter` in the past | Expired | Renew and deploy |
| Name not in subjectAltName | Wrong certificate for this FQDN | Reissue with correct names |
| Chain incomplete (client says untrusted) | Missing intermediate | Install full chain |
| Browser fine, mail client not | Different service uses a different certificate | Check each port separately |

### Zimbra deploy commands (run as root)

```bash
/opt/zimbra/bin/zmcertmgr viewdeployedcrt
/opt/zimbra/bin/zmcertmgr verifycrt comm privkey.pem cert.pem chain.pem
/opt/zimbra/bin/zmcertmgr deploycrt comm cert.pem chain.pem
su - zimbra -c "zmcontrol restart"
```

Carbonio and Stalwart: > **Fill in your exact procedure.**

## Verification
`cert-expiry-check.sh` shows more than 30 days on every endpoint; client warning gone.

## Prevention
Cron expiry check with alerts at 30 / 14 / 7 days (`04-tls-certificates/README.md`).

## Real cases
> **Fill in.**

## RHCSA skills practiced
cron scheduling, systemd service restart, file permissions. See `10-rhcsa-practice/` Tasks 7, 5.
