# Offboarding

## Steps (Zimbra; Carbonio: `carbonio prov` / `carbonio mailbox` equivalents, verify on your version)

```bash
# 1. Lock the account
zmprov ma user1@example.com zimbraAccountStatus locked

# 2. Export the mailbox for retention
zmmailbox -z -m user1@example.com getRestURL "//?fmt=tgz" > user1.tgz

# 3. After the retention period: close, then delete
zmprov ma user1@example.com zimbraAccountStatus closed
zmprov da user1@example.com
```

## Checklist
- [ ] Manager approval recorded
- [ ] Forwarding / auto-reply decided
- [ ] Aliases and list memberships reviewed
- [ ] Export stored securely and retention date noted
- [ ] Account deleted after retention date
