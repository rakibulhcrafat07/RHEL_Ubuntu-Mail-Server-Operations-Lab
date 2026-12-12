# Deployment

## Objective
Install each mail platform on each OS, and record every real step (commands, output, screenshots).

## Layout

The folder is split by OS first, then by platform, the same way as `01-prerequisites/`:

```text
02-deployment/
├── README.md            ← this file
├── comparison.md        ← platforms compared, filled from real installs
├── rhel/                ← mail01-rhel9 (192.168.1.126)
│   ├── README.md
│   ├── zimbra/README.md
│   ├── carbonio/README.md
│   └── stalwart/README.md
└── ubuntu/              ← mail02-ubuntu (192.168.1.159)
    ├── README.md
    ├── zimbra/README.md
    ├── carbonio/README.md
    └── stalwart/README.md
```

Each platform README holds everything for that install: pre-install checks, the exact commands, real output, screenshots (in a `screenshots/` folder next to it), verification, known issues and lessons learned.

## Status

| Platform | RHEL (mail01) | Ubuntu (mail02) |
|---|---|---|
| Zimbra | [Not installed](rhel/zimbra/README.md) | [Not installed](ubuntu/zimbra/README.md) |
| Carbonio CE | [Not installed](rhel/carbonio/README.md) | [Not installed](ubuntu/carbonio/README.md) |
| Stalwart | [Not installed](rhel/stalwart/README.md) | [Not installed](ubuntu/stalwart/README.md) |

## Before you pick a platform

| | Zimbra | Carbonio CE | Stalwart |
|---|---|---|---|
| RAM on our 8 GB VMs | OK for a lab | ⚠️ Vendor minimum 16 GB | Light |
| Own DNS cache on port 53 | Yes: clashes with our dnsmasq, decide first | Yes: clashes with our dnsmasq, decide first | No |
| Data path | `/opt/zimbra` | `/opt/zextras` | `/opt/stalwart` |
| Admin port | 7071 | 6071 | 8080 (setup) |
| RHEL extras | Postfix must be off | CodeReady + EPEL repos, SELinux permissive | None |

## Rules
1. One platform per VM at a time. Restore the snapshot before switching platform.
2. Take a new snapshot after every working install.
3. After each install, fill a column in [`comparison.md`](comparison.md).
