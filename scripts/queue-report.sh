#!/usr/bin/env bash
# Postfix queue summary (Zimbra/Carbonio bundle Postfix).
# Zimbra:   POSTQUEUE=/opt/zimbra/common/sbin/postqueue
# Carbonio: POSTQUEUE=/opt/zextras/common/sbin/postqueue
POSTQUEUE="${POSTQUEUE:-postqueue}"
command -v "$POSTQUEUE" >/dev/null || [ -x "$POSTQUEUE" ] || { echo "postqueue not found: set POSTQUEUE"; exit 1; }
OUT=$("$POSTQUEUE" -p 2>&1)
echo "== Queue summary =="
echo "$OUT" | tail -n 1
echo
echo "== Top deferral reasons =="
echo "$OUT" | grep -E '^\s*\(' | sed 's/^ *//' | sort | uniq -c | sort -rn | head -10
echo
echo "== Top sender addresses in queue =="
echo "$OUT" | awk '/^[0-9A-Fa-f]+[*!]? +[0-9]+ /{print $7}' | sort | uniq -c | sort -rn | head -10
