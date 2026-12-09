#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if command -v node >/dev/null 2>&1; then
  NODE_BIN="$(command -v node)"
else
  export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
  if [ -s "$NVM_DIR/nvm.sh" ]; then
    . "$NVM_DIR/nvm.sh"
    NODE_BIN="$(command -v node || true)"
  fi
fi

if [ -z "${NODE_BIN:-}" ]; then
  echo "Node.js was not found. Run ./scripts/setup-backend.sh first." >&2
  exit 1
fi

if curl -fsS http://127.0.0.1:8787/health >/dev/null 2>&1; then
  echo '{"ok":true,"app":"http://127.0.0.1:8787","appLive":true,"mode":"local-backend"}'
  exit 0
fi

mkdir -p "$ROOT/.work"
nohup "$NODE_BIN" "$ROOT/src/server.mjs" >"$ROOT/.work/wake-tarot.out.log" 2>"$ROOT/.work/wake-tarot.err.log" &

for _ in $(seq 1 45); do
  sleep 2
  if curl -fsS http://127.0.0.1:8787/health >/dev/null 2>&1; then
    echo '{"ok":true,"app":"http://127.0.0.1:8787","appLive":true,"mode":"local-backend"}'
    exit 0
  fi
done

echo "Backend did not become healthy in time. See .work/wake-tarot.err.log" >&2
exit 1
