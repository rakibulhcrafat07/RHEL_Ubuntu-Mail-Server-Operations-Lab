# Changelog

## [Unreleased]
- Initial repository structure
- prerequisites: split checklist into ubuntu/ and rhel/; add mail02 (Ubuntu 22.04) lab record
- prerequisites/ubuntu: results, steps and 16 screenshots now in ubuntu/README.md (14 of 16 ticked)
- prerequisites/rhel: mail01 (RHEL 9.9) results, steps and 18 screenshots (14 of 16 ticked)
- README: lab servers table and status; docs: real lab topology, case log (5 cases), references; prerequisites: side-by-side results and lessons learned
- deployment: split into rhel/ and ubuntu/, one README per platform (Zimbra, Carbonio, Stalwart)
- prerequisites: item 9 done (Kali reachability); open-port and SMTP banner check moved to 02-deployment post-install
- deployment: Carbonio CE 26.9.3 on Ubuntu (mail02) documented A to Z with theory and 11 screenshots; Zimbra dropped, RHEL kept for RHCSA, Stalwart planned on mail03
- deployment/carbonio: domain settings (Step 12), external port check from Kali (Step 13), Thunderbird IMAP/SMTP test (Step 14), 9 new screenshots; prerequisites/ubuntu item 9 second half done
- deployment/carbonio: final. Complete for mail; chat/video troubleshooting log added (root cause: RabbitMQ password mismatch; blocked by VM clock going backwards), unresolved by choice
