#!/usr/bin/env bash
set -euo pipefail

HOST="$1"

if [[ -z "$HOST" ]]; then
  echo "Usage: $0 <host>"
  exit 1
fi

CERT="${HOME}/.ssh/id_ed25519-cert.pub"

if [[ ! -f "$CERT" ]]; then
  echo "❌ No SSH certificate found: $CERT"
  exit 2
fi

echo "🔐 SSH CA validation for $HOST"

OUTPUT=$(ssh -vv \
  -o BatchMode=yes \
  -o ConnectTimeout=5 \
  -o PreferredAuthentications=publickey \
  "$HOST" true 2>&1 || true)

# Did the client offer a cert?
if echo "$OUTPUT" | grep -q "Offering public key.*-cert.pub"; then
  echo "  ✅ Client offered SSH certificate"
else
  echo "  ❌ Client did NOT offer a certificate"
  exit 3
fi

# Did the server accept it?
if echo "$OUTPUT" | grep -Eq "ED25519-CERT|publickey-cert|Server accepts key: .*CERT"
"; then
  echo "  ✅ Server accepted certificate (CA trust OK)"
else
  echo "  ❌ Server did NOT accept certificate"
  exit 4
fi
