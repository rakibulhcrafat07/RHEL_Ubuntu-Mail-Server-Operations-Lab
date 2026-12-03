#!/usr/bin/env bash
# Mail DNS / port / TLS health check.
# Usage: DKIM_SELECTOR=<selector> ./mail-diag.sh <domain> [mail-host]
set -u
DOMAIN="${1:?Usage: $0 <domain> [mail-host]}"
HOST="${2:-}"

for tool in dig openssl timeout; do
  command -v "$tool" >/dev/null || { echo "missing tool: $tool"; exit 1; }
done

echo "== MX for $DOMAIN =="
dig +short MX "$DOMAIN"

if [ -z "$HOST" ]; then
  HOST=$(dig +short MX "$DOMAIN" | sort -n | head -1 | awk '{print $2}' | sed 's/\.$//')
fi
[ -z "$HOST" ] && { echo "No MX found and no host given"; exit 1; }
echo; echo "== Mail host: $HOST =="

echo "-- A record --"
dig +short A "$HOST"
IP=$(dig +short A "$HOST" | head -1)

echo "-- PTR --"
if [ -n "$IP" ]; then dig +short -x "$IP"; else echo "no A record"; fi

echo; echo "== SPF =="
dig +short TXT "$DOMAIN" | grep -i 'v=spf1' || echo "no SPF record"

echo; echo "== DMARC =="
dig +short TXT "_dmarc.$DOMAIN" || true

echo; echo "== DKIM =="
if [ -n "${DKIM_SELECTOR:-}" ]; then
  dig +short TXT "${DKIM_SELECTOR}._domainkey.$DOMAIN"
else
  echo "set DKIM_SELECTOR=<selector> to check DKIM"
fi

echo; echo "== Ports on $HOST =="
for p in 25 465 587 143 993 110 995 443; do
  if timeout 5 bash -c "</dev/tcp/$HOST/$p" 2>/dev/null; then
    echo "$p open"
  else
    echo "$p closed/filtered"
  fi
done

echo; echo "== SMTP STARTTLS certificate (587) =="
echo | timeout 10 openssl s_client -starttls smtp -connect "$HOST:587" -servername "$HOST" 2>/dev/null \
  | openssl x509 -noout -subject -issuer -dates 2>/dev/null || echo "no certificate on 587"

echo; echo "== IMAPS certificate (993) =="
echo | timeout 10 openssl s_client -connect "$HOST:993" -servername "$HOST" 2>/dev/null \
  | openssl x509 -noout -subject -issuer -dates 2>/dev/null || echo "no certificate on 993"
