# Delivered to Spam / Rejected for Reputation / Blacklisted

## Symptom
Recipients get mail in spam, or bounces mention policy, reputation or a blocklist.

## Diagnosis

```bash
DKIM_SELECTOR=<selector> ./scripts/mail-diag.sh example.com mail.example.com
dig +short -x <server-public-IP>           # PTR must equal the mail FQDN
```

1. Send a test to an external mailbox → **Show original** → check `spf`, `dkim`, `dmarc` results.
2. Read the bounce text: it usually names the list or the policy.
3. Check the sending IP on public blocklist lookup services (external tools).
4. Check the queue for abnormal volume from one user (`03-queue-stuck-deferred.md`).

| Finding | Cause | Fix |
|---|---|---|
| spf=fail | IP missing from SPF | Update the SPF TXT (single record) |
| dkim=fail / none | Key not published or mismatched | Regenerate/publish DKIM (`05-onboarding/01-new-domain.md`) |
| dmarc=fail | Neither aligned | Fix SPF/DKIM alignment first |
| PTR missing or mismatched | Reverse DNS not set | Ask the IP owner/upstream to set PTR |
| IP listed | Past abuse or compromised account | Remove cause first, then request delisting |
| New IP, no reputation | Cold IP | Send low volume, increase gradually |

## Verification
Headers show spf, dkim, dmarc = pass; test mail lands in inbox at major providers.

## Prevention
Rate limits, outbound queue alerts, strong passwords, brute-force protection (`06-security-hardening/`).

## Real cases
> **Fill in.**

## RHCSA skills practiced
DNS and network verification. See `10-rhcsa-practice/` Task 0.
