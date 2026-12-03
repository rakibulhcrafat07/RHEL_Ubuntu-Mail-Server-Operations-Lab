# Sanitization Rule

Before every commit, remove or replace:

| Item | Replace with |
|---|---|
| Client / company names | `Client-A`, `example.com` |
| Real domains | `example.com`, `mail.example.com` |
| Public IPs | `203.0.113.x` (TEST-NET-3) |
| Private IPs of production | `192.168.100.x` (lab range) |
| ASNs | `AS64500` |
| Passwords, API keys, tokens, private keys | never commit |
| Mailbox / user names | `user1@example.com` |
| MAC addresses, serials, subscriber IDs | remove |

Check before pushing:

```bash
git diff --cached | grep -Ei 'password|passwd|secret|token|BEGIN (RSA |EC )?PRIVATE KEY'
```
