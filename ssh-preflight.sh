#!/usr/bin/env bash
set -euo pipefail

HOST="${1:-}"

if [[ -z "$HOST" ]]; then
  echo "Usage: $0 <hostname>"
  exit 1
fi

echo "== SSH preflight for: $HOST =="

echo
echo "[1/4] Name resolution"
if getent hosts "$HOST" >/dev/null; then
  getent hosts "$HOST"
else
  echo "❌ Hostname not resolvable"
  exit 2
fi

echo
echo "[2/4] Network reachability (ICMP)"
if ping -c 1 -W 2 "$HOST" >/dev/null; then
  echo "✅ Ping OK"
else
  echo "⚠️ Ping failed (may still allow SSH)"
fi

echo
echo "[3/4] TCP port 22"
if timeout 3 bash -c "</dev/tcp/$HOST/22" 2>/dev/null; then
  echo "✅ SSH port reachable"
else
  echo "❌ SSH port not reachable"
  exit 3
fi

echo
echo "[4/4] SSH handshake (no auth)"
ssh -o BatchMode=yes \
    -o ConnectTimeout=5 \
    -o PreferredAuthentications=none \
    "$HOST" true 2>&1 | grep -E "Permission denied|Authenticated|success" || true

echo
echo "✔ Preflight complete"
