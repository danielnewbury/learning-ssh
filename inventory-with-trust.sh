#!/usr/bin/env bash
set -euo pipefail

INVENTORY="inventory.ini"

declare -a CA_OK
declare -a CA_MISSING

while read -r host; do
  [[ "$host" =~ ^\[.*\]$ ]] && continue
  [[ -z "$host" ]] && continue

  if ./ssh-ca-preflight.sh "$host" >/dev/null 2>&1; then
    CA_OK+=("$host")
  else
    CA_MISSING+=("$host")
  fi
done < "$INVENTORY"

{
  echo "[ca_trusted]"
  for h in "${CA_OK[@]}"; do echo "$h"; done
  echo
  echo "[ca_missing]"
  for h in "${CA_MISSING[@]}"; do echo "$h"; done
} > inventory.trust.ini

echo "✔ Trust-aware inventory written to inventory.trust.ini"
