# DNS and Deliverability

## Objective
Publish and verify MX, SPF, DKIM, DMARC and PTR for a mail domain.

## Records (lab values)

| Type | Name | Value |
|---|---|---|
| A | mail.example.com | 203.0.113.10 |
| MX | example.com | 10 mail.example.com. |
| PTR | 10.113.0.203.in-addr.arpa | mail.example.com. |
| TXT (SPF) | example.com | `v=spf1 mx -all` |
| TXT (DKIM) | `<selector>._domainkey.example.com` | `v=DKIM1; k=rsa; p=<public-key>` |
| TXT (DMARC) | `_dmarc.example.com` | `v=DMARC1; p=none; rua=mailto:dmarc@example.com` |

> PTR is set by whoever owns the IP block (the ISP/upstream), not in your zone.
> Start DMARC with `p=none`, review reports, then move to `quarantine` and `reject`.

## Verification

```bash
dig +short MX example.com
dig +short A mail.example.com
dig +short -x 203.0.113.10
dig +short TXT example.com | grep spf1
dig +short TXT _dmarc.example.com
dig +short TXT <selector>._domainkey.example.com
```

Or all at once:

```bash
DKIM_SELECTOR=<selector> ./scripts/mail-diag.sh example.com mail.example.com
```

## Alignment test
Send a mail to an external mailbox, open **Show original / headers** and confirm:

```
spf=pass
dkim=pass
dmarc=pass
```

## Common mistakes

| Mistake | Effect |
|---|---|
| Missing PTR or PTR ≠ A record | Rejected or marked as spam |
| MX points to an IP or a CNAME | Delivery failures |
| Two SPF records | SPF permerror |
| DKIM public key split or truncated in DNS | dkim=fail |
| DMARC `p=reject` before SPF/DKIM pass | Legitimate mail rejected |

## Lessons learned
> **Fill in.**
