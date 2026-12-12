# Deployment on Ubuntu (`mail02-ubuntu`)

Server: `mail02.lab.example.com` (`192.168.1.159`), Ubuntu 22.04.5 LTS. Prerequisites: [`01-prerequisites/ubuntu/`](../../01-prerequisites/ubuntu/README.md). Restore point: snapshot `01-base-clean`.

| Platform | Record | Status |
|---|---|---|
| Zimbra | [`zimbra/`](zimbra/README.md) | Not installed |
| Carbonio CE | [`carbonio/`](carbonio/README.md) | Not installed |
| Stalwart | [`stalwart/`](stalwart/README.md) | Not installed |

Install **one platform at a time** on this VM. Before trying another platform, restore the snapshot, so the platforms never share one system.
