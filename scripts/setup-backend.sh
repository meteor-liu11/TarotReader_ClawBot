#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="$ROOT/.env"

echo "Tarot ClawBot - local backend setup (no OpenClaw)"

if ! command -v node >/dev/null 2>&1; then
  export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
  if [ ! -s "$NVM_DIR/nvm.sh" ]; then
    echo "Node.js not found. Installing Node via nvm (user-space, no root required)..."
    curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash
  fi
  . "$NVM_DIR/nvm.sh"
  nvm install 22
  nvm use 22
fi

NODE_BIN="$(command -v node)"
echo "  node $("$NODE_BIN" --version)"

if [ -f "$ENV_FILE" ]; then
  echo "  .env already exists; leaving it unchanged."
else
  cat > "$ENV_FILE" <<'EOF'
PORT=8787
HOST=127.0.0.1
PUBLIC_BASE_URL=http://127.0.0.1:8787
GATEWAY_MODE=mock
READING_MODE=template
OPENAI_API_KEY=
OPENAI_BASE_URL=https://api.openai.com/v1
OPENAI_MODEL=gpt-4o-mini
AGENT_ID=tarot
CHANNEL=workbuddy
EOF
  echo "  Wrote .env for local backend mode."
fi

echo "Starting the local backend now..."
bash "$ROOT/scripts/wake-tarot.sh"
echo "Backend is running. Let your agent read $ROOT/skills/workbuddy-tarot/SKILL.md"
