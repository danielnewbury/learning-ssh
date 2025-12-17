#!/usr/bin/env bash
set -euo pipefail

# --- load dependencies helper ---
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/deps.sh"

# --- dependencies for this script ---
require ip nmap getent awk sort

INVENTORY="inventory.ini"

SUBNET=$(ip -o -f inet addr show | awk '/scope global/ {print $4}' | head -n1)

echo "🔍 Scanning subnet: $SUBNET"

mapfile -t IPS < <(
  nmap -p 22 --open "$SUBNET" -oG - | awk '/22\/open/ {print $2}'
)

if (( ${#IPS[@]} == 0 )); then
  echo "❌ No SSH hosts found"
  exit 3
fi

echo "📝 Writing inventory to $INVENTORY"

{
  echo "[all]"
  for ip in "${IPS[@]}"; do
    name=$(getent hosts "$ip" | awk '{print $2}' || true)
    [[ -n "$name" ]] && echo "$name" || echo "$ip"
  done
} | awk '!seen[$0]++' > "$INVENTORY"


echo "✔ Inventory generated: $INVENTORY"
