# Queue Stuck / Deferred Mail

## Symptom
Queue grows; messages are `deferred`; users report delays.

## Diagnosis

```bash
# Zimbra: /opt/zimbra/common/sbin/postqueue   Carbonio: /opt/zextras/common/sbin/postqueue
postqueue -p | tail -1                      # queue size
POSTQUEUE=postqueue ./scripts/queue-report.sh   # top reasons and sender domains
postcat -vq <QUEUE_ID>                      # inspect one message
```

Stalwart does not use Postfix: use its own queue view (admin UI/CLI). > **Fill in your method.**

| Reason in queue output | Cause | Fix |
|---|---|---|
| `Host or domain name not found` / `Name service error` | DNS resolver failing | Test `dig example.org @<resolver>`; fix resolver |
| `Connection timed out` to port 25 | Outbound 25 blocked or remote down | Test `timeout 5 bash -c '</dev/tcp/<mx>/25'` |
| `421` / `450` / `451` | Remote throttling or greylisting | Wait; retries are automatic |
| `Connection refused` | Remote MX down | Wait or contact the remote admin |
| Many messages from one local sender | Compromised account / spam run | Lock account, change password, review logs |
| `No space left on device` | Disk full | `07-disk-full-mailstore.md` |

## Actions

```bash
postqueue -f                      # flush: retry all now
postsuper -d <QUEUE_ID>           # delete one message
postsuper -d ALL deferred         # delete all deferred (use with care, only after approval)
```

## Compromised account response

```bash
zmprov ma user1@example.com zimbraAccountStatus locked    # Carbonio: carbonio prov
zmprov sp user1@example.com '<new-strong-password>'
```
Then clean the queue for that sender, review login source IPs in the logs, and re-check blacklist status (`04-delivered-to-spam-blacklisted.md`).

## Verification
`postqueue -p | tail -1` shows empty or shrinking queue; new test mail delivered.

## Real cases
> **Fill in.**

## RHCSA skills practiced
Log analysis, systemd timers for scheduled reports. See `10-rhcsa-practice/` Task 6.
