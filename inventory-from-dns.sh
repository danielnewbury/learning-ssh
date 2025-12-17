#!/usr/bin/env bash
set -euo pipefail

# --- self permissions ---
[[ -x "$0" ]] || chmod +x "$0" 2>/dev/null || true

# --- deps ---
require() {
  local missing=()
  for cmd in "$@"; do
    command -v "$cmd" >/dev/null || missing+=("$cmd")
  done
  (( ${#missing[@]} )) && {
    echo "❌ Missing dependencies: ${missing[*]}"
    exit 2
  }
}

require getent awk sort

ZONE="${1:-lan}"
INVENTORY="inventory.ini"

echo "🌐 Building inventory from DNS zone: $ZONE"

# Pull all hosts known to NSS (DNS, mDNS, etc.)
mapfile -t HOSTS < <(
  getent hosts | awk '{print $2}' | grep "\.$ZONE\$" | sort -u
)

if (( ${#HOSTS[@]} == 0 )); then
  echo "❌ No hosts found in DNS for zone .$ZONE"
  exit 3
fi

echo "📝 Writing inventory to $INVENTORY"

{
  echo "[all]"
  for host in "${HOSTS[@]}"; do
    echo "$host"
  done
} > "$INVENTORY"

echo "✔ Inventory generated from DNS"
