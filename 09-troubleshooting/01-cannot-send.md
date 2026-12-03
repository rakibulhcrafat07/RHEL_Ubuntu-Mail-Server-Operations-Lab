# User Cannot Send Mail

## Symptom
Client shows send error, or messages stay in Outbox.

## Quick checks
1. Can the user receive? (If yes, the problem is submission/outbound.)
2. Exact error text from the client or bounce.
3. Port 587/465 reachable from the user's network?

## Diagnosis

```bash
# Port and TLS from the client side
openssl s_client -starttls smtp -connect mail.example.com:587 -servername mail.example.com </dev/null

# Full submission test (swaks prompts for the password if none is given)
swaks --to external@example.org --from user1@example.com \
  --server mail.example.com --port 587 --tls --auth LOGIN --auth-user user1@example.com --auth-password

# Server side: follow the log while testing
tail -f /var/log/zimbra.log        # Carbonio: /var/log/carbonio.log
```

| Finding | Cause | Fix |
|---|---|---|
| `Relay access denied` | Auth not used by client, or wrong username | Enable SMTP auth, full email as username |
| `535 authentication failed` | Wrong password / locked account | `05-login-auth-failed.md` |
| Connection timeout on 587/465 | Firewall / ISP block | `firewall-cmd --list-all`, upstream rules |
| `4xx` temp fail at the remote side | Remote greylisting / DNS | `03-queue-stuck-deferred.md` |
| `5.7.1` from remote | Reputation / SPF / PTR | `04-delivered-to-spam-blacklisted.md` |
| Only large mails fail | Message size limit | Check platform and postfix size limits |

### Platform checks (Zimbra / Carbonio)

```bash
zmprov gs $(zmhostname) zimbraMtaMyNetworks
zmprov gs $(zmhostname) zimbraMtaRelayHost
zmprov ga user1@example.com zimbraAccountStatus
```
Carbonio: replace `zmprov` with `carbonio prov`.

## Verification
Send to an external mailbox, confirm delivery and `spf/dkim/dmarc=pass` in headers.

## Prevention
Client settings template: `05-onboarding/03-mail-client-setup.md`.

## Real cases
> **Fill in** (sanitized): date, symptom, root cause, fix.

## RHCSA skills practiced
firewalld, networking tools (`ss`, `dig`), log reading. See `10-rhcsa-practice/` Tasks 0, 4, 10.
