#!/usr/bin/env bash
# 在豆包云电脑 / Debian 沙箱里一次性启动塔罗后端。
# 用法：bash scripts/cloud-start.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

ensure_node() {
  if command -v node >/dev/null 2>&1; then
    local major
    major="$(node -p 'process.versions.node.split(".")[0]')"
    if [ "$major" -ge 22 ]; then return 0; fi
  fi
  echo "Node.js 22+ not found; installing to user space..."
  export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
  if [ ! -s "$NVM_DIR/nvm.sh" ]; then
    curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash || true
  fi
  if [ -s "$NVM_DIR/nvm.sh" ]; then
    . "$NVM_DIR/nvm.sh"
    nvm install 22 >/dev/null 2>&1 || true
    nvm use 22 >/dev/null 2>&1 || true
  fi
  if command -v node >/dev/null 2>&1; then
    local m2
    m2="$(node -p 'process.versions.node.split(".")[0]')"
    if [ "$m2" -ge 22 ]; then return 0; fi
  fi

  local ver="v22.14.0"
  local arch
  arch="$(uname -m)"
  case "$arch" in
    x86_64) arch="x64" ;;
    aarch64|arm64) arch="arm64" ;;
    *) echo "Unsupported CPU arch: $arch" >&2; return 1 ;;
  esac
  local base="$HOME/.local/node-$ver-linux-$arch"
  if [ ! -x "$base/bin/node" ]; then
    mkdir -p "$HOME/.local"
    curl -fsSL "https://nodejs.org/dist/$ver/node-$ver-linux-$arch.tar.gz" -o /tmp/tarot-node.tgz || return 1
    tar -xzf /tmp/tarot-node.tgz -C "$HOME/.local" || return 1
  fi
  export PATH="$base/bin:$PATH"
  command -v node >/dev/null 2>&1
}

detect_base() {
  if [ -n "${TAROT_PUBLIC_BASE_URL:-}" ]; then
    echo "${TAROT_PUBLIC_BASE_URL%/}"
    return
  fi
  local ip=""
  for u in https://api.ipify.org https://ifconfig.me/ip https://ipv4.icanhazip.com; do
    ip="$(curl -fsS --max-time 8 "$u" 2>/dev/null | tr -d '[:space:]')" || true
    [ -n "$ip" ] && break
  done
  if [ -n "$ip" ]; then
    echo "http://${ip}:8787"
  else
    echo "http://127.0.0.1:8787"
  fi
}

ensure_node || { echo "Failed to install Node.js 22+." >&2; exit 1; }
echo "node $(node -v)"

BASE="$(detect_base)"

cat > .env <<EOF
PORT=8787
HOST=0.0.0.0
PUBLIC_BASE_URL=${BASE}
GATEWAY_MODE=mock
READING_MODE=template
OPENAI_API_KEY=
OPENAI_BASE_URL=https://api.openai.com/v1
OPENAI_MODEL=gpt-4o-mini
AGENT_ID=tarot
CHANNEL=workbuddy
EOF

mkdir -p .work
if curl -fsS --max-time 4 http://127.0.0.1:8787/health >/dev/null 2>&1; then
  echo "Backend already running."
else
  echo "Starting backend..."
  nohup node src/server.mjs >.work/cloud-server.log 2>.work/cloud-server.err.log &
fi

ok=0
for _ in $(seq 1 45); do
  sleep 1
  if curl -fsS --max-time 4 http://127.0.0.1:8787/health >/dev/null 2>&1; then ok=1; break; fi
done

if [ "$ok" -ne 1 ]; then
  echo "Backend did not become healthy. See .work/cloud-server.err.log" >&2
  tail -n 30 .work/cloud-server.err.log >&2 || true
  exit 1
fi

echo "health: $(curl -fsS http://127.0.0.1:8787/health)"
echo "public base: ${BASE}"
echo ""
echo "手机测试：${BASE}/health"
echo "能打开 → 抽牌链接也能在手机上打开。"
echo "打不开 → 这个沙箱没有公网入站端口，需要加隧道或换公网后端。"
