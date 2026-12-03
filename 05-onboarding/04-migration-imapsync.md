# Mailbox Migration with imapsync

## Objective
Copy mailboxes from the old server to the new platform with no data loss.

## Plan
1. Lower DNS TTL on MX to 300 s, 24–48 h before cutover.
2. Create target mailboxes first.
3. Run a **dry run**, then a first full sync, then a final delta sync at cutover.
4. Switch MX. Run one more delta sync after the switch.

## Commands

```bash
# Dry run first
imapsync \
  --host1 old.example.com --user1 user1@example.com --passfile1 /root/p1 --ssl1 \
  --host2 mail.example.com --user2 user1@example.com --passfile2 /root/p2 --ssl2 \
  --automap --dry

# Real run (remove --dry)
```

Use password files (mode 600) so passwords do not appear in the process list; delete them afterward.

## Verification
- [ ] Folder counts match
- [ ] Message counts match per folder (compare imapsync summary)
- [ ] Sent / Drafts mapped correctly
- [ ] User confirms recent mail present

## Lessons learned
> **Fill in.**
