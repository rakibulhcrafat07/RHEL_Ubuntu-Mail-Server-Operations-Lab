#!/usr/bin/env bash
# Bulk mailbox creation. Run as the service user (zimbra / zextras).
# CSV header: email,displayName,password     (no commas inside fields)
# Usage: PROV="zmprov" ./bulk-create-users.sh users.csv      # Carbonio: PROV="carbonio prov"
set -euo pipefail
CSV="${1:?Usage: $0 users.csv}"
PROV="${PROV:-zmprov}"
[ -f "$CSV" ] || { echo "file not found: $CSV"; exit 1; }
ok=0; fail=0
while IFS=, read -r email name pass; do
  [ -z "${email:-}" ] && continue
  echo "Creating $email"
  if $PROV ca "$email" "$pass" displayName "$name" zimbraPasswordMustChange TRUE; then
    ok=$((ok+1))
  else
    echo "FAILED: $email" >&2; fail=$((fail+1))
  fi
done < <(tail -n +2 "$CSV")
echo "Done. created=$ok failed=$fail"
echo "Delete the CSV now:  shred -u $CSV"
