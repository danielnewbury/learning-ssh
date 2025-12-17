#!/usr/bin/env bash
set -euo pipefail

detect_pkg_mgr() {
  if command -v apt >/dev/null 2>&1; then
    echo "apt"
  else
    echo "unsupported"
  fi
}

require() {
  local missing=()

  for cmd in "$@"; do
    command -v "$cmd" >/dev/null 2>&1 || missing+=("$cmd")
  done

  if (( ${#missing[@]} == 0 )); then
    return 0
  fi

  echo "❌ Missing dependencies: ${missing[*]}"

  local pm
  pm=$(detect_pkg_mgr)

  if [[ "$pm" != "apt" ]]; then
    echo "❌ Unsupported package manager"
    exit 2
  fi

  echo
  read -rp "➡ Install missing packages now? [y/N]: " ans
  if [[ "$ans" =~ ^[Yy]$ ]]; then
    sudo apt update
    sudo apt install -y "${missing[@]}"
  else
    echo "❌ Dependencies not installed"
    exit 2
  fi
}
