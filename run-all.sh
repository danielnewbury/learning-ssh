#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "🚀 Starting SSH discovery & preflight pipeline"
echo

echo "== Step 1: Scan network → inventory =="
"$SCRIPT_DIR/scan-to-inventory.sh"

echo
echo "== Step 2: Inventory contents =="
cat "$SCRIPT_DIR/inventory.ini"

echo
echo "== Step 3: Preflight from inventory =="
"$SCRIPT_DIR/preflight-from-inventory.sh"

echo
echo "✔ All done"
