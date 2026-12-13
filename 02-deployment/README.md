# Deployment

## Objective
Install mail platforms in the lab and record every real step: commands, output, screenshots, problems and fixes.

## Plan

| Platform | OS / VM | Status | Record |
|---|---|---|---|
| **Carbonio CE 26.9.3** | Ubuntu 22.04 / `mail02-ubuntu` (16 GB RAM) | ✅ complete for mail (all mail tests passed); ⚠️ chat/video unresolved, stopped by choice | [`ubuntu/carbonio/`](ubuntu/carbonio/README.md) |
| **Stalwart** | Ubuntu 22.04 / `mail03-stalwart` (clone of mail02, `.160`) | ⏳ planned | [`ubuntu/stalwart/`](ubuntu/stalwart/README.md) |
| Zimbra | | Dropped for now | |
| (none) | RHEL 9.9 / `mail01-rhel9` | Kept for RHCSA practice | [`rhel/`](rhel/README.md) |

## Layout

```text
02-deployment/
├── README.md            ← this file
├── comparison.md        ← platforms compared, filled from real installs
├── ubuntu/
│   ├── README.md
│   ├── carbonio/        ← README.md + screenshots/
│   └── stalwart/        ← README.md
└── rhel/
    └── README.md        ← not planned now
```

Each platform README has two parts:
1. **Theory**: the basic ideas in plain English, with simple examples.
2. **Install, step by step**: real commands, real output, screenshots, known issues, lessons learned.

## Rules
1. One platform per VM.
2. Check the vendor RAM minimum first (Carbonio: 16 GB).
3. Grey out passwords and personal details in screenshots. Never write real passwords in docs.
4. Take a snapshot after every working install.
5. After each install, fill a column in [`comparison.md`](comparison.md).
