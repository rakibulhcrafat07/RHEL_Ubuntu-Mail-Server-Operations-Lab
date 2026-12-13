# Deployment on Ubuntu

| Platform | VM | FQDN / IP | Record | Status |
|---|---|---|---|---|
| Carbonio CE 26.9.3 | `mail02-ubuntu` | `mail02.lab.example.com` / `192.168.1.159` | [`carbonio/`](carbonio/README.md) | ✅ complete for mail (all mail tests passed); ⚠️ chat/video unresolved, stopped by choice |
| Stalwart | `mail03-stalwart` (full clone of mail02) | `mail03.lab.example.com` / `192.168.1.160` (planned) | [`stalwart/`](stalwart/README.md) | ⏳ planned |

Prerequisites: [`01-prerequisites/ubuntu/`](../../01-prerequisites/ubuntu/README.md).

One platform per VM. Stalwart gets its own VM (a clone), so Carbonio on mail02 stays untouched.
