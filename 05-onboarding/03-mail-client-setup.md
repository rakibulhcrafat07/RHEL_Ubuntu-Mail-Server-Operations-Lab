# Mail Client Settings (template for users)

| Setting | Value |
|---|---|
| Username | full email address |
| Incoming (IMAP) server | mail.example.com |
| IMAP port / security | 993 / SSL/TLS |
| Outgoing (SMTP) server | mail.example.com |
| SMTP port / security | 587 / STARTTLS (or 465 / SSL/TLS) |
| SMTP authentication | required, same username and password |
| Webmail | https://mail.example.com |

> Confirm which ports and security modes are enabled on your platform before sending this to users.

## Common client errors

| Error | Likely cause |
|---|---|
| Certificate warning | Name mismatch or untrusted chain → `../09-troubleshooting/06-cert-expired-or-invalid.md` |
| Authentication failed | Wrong username format or account locked → `../09-troubleshooting/05-login-auth-failed.md` |
| Cannot send, can receive | SMTP auth missing or port blocked → `../09-troubleshooting/01-cannot-send.md` |
