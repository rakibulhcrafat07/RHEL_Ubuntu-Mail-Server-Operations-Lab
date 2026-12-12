# Deployment on RHEL (`mail01-rhel9`)

Server: `mail01.lab.example.com` (`192.168.1.126`), RHEL 9.9. Prerequisites: [`01-prerequisites/rhel/`](../../01-prerequisites/rhel/README.md). Restore point: snapshot `01-prereq-done`.

| Platform | Record | Status |
|---|---|---|
| Zimbra | [`zimbra/`](zimbra/README.md) | Not installed |
| Carbonio CE | [`carbonio/`](carbonio/README.md) | Not installed |
| Stalwart | [`stalwart/`](stalwart/README.md) | Not installed |

Install **one platform at a time** on this VM. Before trying another platform, restore the snapshot, so the platforms never share one system.
