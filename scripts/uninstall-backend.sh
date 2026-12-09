#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "Tarot ClawBot - local backend cleanup"
read -r -p "Type YES to stop the backend and delete .env/data/.work: " CONFIRM
if [ "$CONFIRM" != "YES" ]; then
  echo "Cancelled."
  exit 0
fi

pkill -f "$ROOT/src/server.mjs" 2>/dev/null || true
rm -rf "$ROOT/.env" "$ROOT/data" "$ROOT/.work"

echo "Cleanup done. Delete the extracted project folder to finish uninstalling."
