#!/usr/bin/env bash
# Usage: ./cert-expiry-check.sh host[:port] [host[:port] ...]   (default port 443)
# Exit code 1 if any certificate expires in < 30 days or cannot be read.
[ $# -eq 0 ] && { echo "Usage: $0 host[:port] ..."; exit 2; }
rc=0
for t in "$@"; do
  h="${t%%:*}"; p="${t##*:}"; [ "$h" = "$p" ] && p=443
  end=$(echo | timeout 10 openssl s_client -connect "$h:$p" -servername "$h" 2>/dev/null \
        | openssl x509 -noout -enddate 2>/dev/null | cut -d= -f2)
  if [ -z "$end" ]; then echo "$h:$p  ERROR (no certificate)"; rc=1; continue; fi
  days=$(( ( $(date -d "$end" +%s) - $(date +%s) ) / 86400 ))
  flag="OK"; [ "$days" -lt 30 ] && { flag="WARN"; rc=1; }
  echo "$flag  $h:$p  expires $end  ($days days)"
done
exit $rc
