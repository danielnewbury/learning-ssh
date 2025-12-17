#!/usr/bin/env bash
set -euo pipefail

INVENTORY="inventory.ini"

if [[ ! -f "$INVENTORY" ]]; then
  echo "❌ Inventory not found: $INVENTORY"
  exit 1
fi

while read -r host; do
  [[ "$host" =~ ^\[.*\]$ ]] && continue
  [[ -z "$host" ]] && continue

  echo
  echo "=============================="
  echo "🔎 Preflight: $host"

  # Name resolution
  if getent hosts "$host" >/dev/null; then
    echo "✅ Name resolution OK"
  else
    echo "⚠️ Name resolution failed"
  fi

  # SSH port
  if timeout 3 bash -c "</dev/tcp/$host/22" 2>/dev/null; then
    echo "✅ SSH port reachable"
  else
    echo "❌ SSH port unreachable"
    continue
  fi

  # SSH CA validation
  if ./ssh-ca-preflight.sh "$host"; then
    echo "✅ SSH CA trust verified"
  else
    echo "⚠️ SSH CA trust NOT established"
  fi

  # SSH handshake (no auth)
  ssh -o BatchMode=yes \
      -o ConnectTimeout=5 \
      -o PreferredAuthentications=none \
      "$host" true 2>&1 | \
      grep -E "Permission denied|Authenticated" || true

done < "$INVENTORY"
