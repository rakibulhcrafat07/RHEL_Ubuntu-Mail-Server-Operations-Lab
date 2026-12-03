# New User, Alias and Distribution List

## Objective
Create mailboxes consistently.

## Commands (Zimbra; for Carbonio prefix with `carbonio prov` instead of `zmprov`)

```bash
# Create mailbox, force password change on first login
zmprov ca user1@example.com 'TempPass#123' displayName 'User One' zimbraPasswordMustChange TRUE

# Alias
zmprov aaa user1@example.com info@example.com

# Distribution list and member
zmprov cdl team@example.com
zmprov adlm team@example.com user1@example.com

# Inspect
zmprov ga user1@example.com zimbraAccountStatus zimbraMailQuota
```

Run as the service user (`zimbra` for Zimbra, `zextras` for Carbonio).

## Bulk creation

```bash
# users.csv header: email,displayName,password   (no commas inside fields)
PROV="zmprov" ./scripts/bulk-create-users.sh users.csv      # Carbonio: PROV="carbonio prov"
shred -u users.csv    # delete the file after use
```

## Stalwart
> **Fill in:** how accounts are created in your Stalwart setup (UI/CLI/directory).

## Verification
- [ ] User can log in to webmail
- [ ] IMAP login works from a client
- [ ] Test send and receive
- [ ] Password change forced at first login
