#!/usr/bin/env bash
# 在豆包云电脑 / Debian 沙箱里一次性启动塔罗后端。
# 云电脑没有公网入站端口，默认再开一条 localhost.run 隧道，
# 让抽牌链接能在手机上打开。用法：bash scripts/cloud-start.sh
# 不想开隧道（本机/已有公网）时：TAROT_TUNNEL=0 bash scripts/cloud-start.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
mkdir -p .work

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

detect_public_ip_base() {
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

start_tunnel() {
  if [ "${TAROT_TUNNEL:-1}" = "0" ]; then
    return 0
  fi
  if ! command -v ssh >/dev/null 2>&1; then
    echo "ssh not found; skipping tunnel." >&2
    return 0
  fi
  local log=".work/tunnel.log"
  : > "$log"
  echo "Starting localhost.run tunnel..." >&2
  nohup ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
    -o ServerAliveInterval=30 -o ExitOnForwardFailure=yes \
    -R 80:localhost:8787 nokey@localhost.run >"$log" 2>&1 &
  local url=""
  for _ in $(seq 1 40); do
    sleep 1
    url="$(grep -oE 'https://[a-zA-Z0-9.-]+\.(lhr\.life|localhost\.run)' "$log" 2>/dev/null \
      | grep -vE '^https://(admin\.)?localhost\.run$' | head -n1 || true)"
    [ -n "$url" ] && break
  done
  if [ -n "$url" ]; then
    echo "$url"
  else
    echo "Tunnel did not produce a URL; see .work/tunnel.log" >&2
  fi
}

ensure_node || { echo "Failed to install Node.js 22+." >&2; exit 1; }
echo "node $(node -v)"

TUNNEL_URL="$(start_tunnel)"
if [ -n "$TUNNEL_URL" ]; then
  BASE="$TUNNEL_URL"
  echo "tunnel: $BASE"
else
  BASE="$(detect_public_ip_base)"
  echo "no tunnel; base: $BASE"
fi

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

# 已有服务时重启一次，让它读到新的 PUBLIC_BASE_URL。
if curl -fsS --max-time 3 http://127.0.0.1:8787/health >/dev/null 2>&1; then
  pkill -f 'src/server.mjs' >/dev/null 2>&1 || true
  sleep 1
fi

echo "Starting backend..."
nohup node src/server.mjs >.work/cloud-server.log 2>.work/cloud-server.err.log &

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

if [ -n "$TUNNEL_URL" ]; then
  tunnel_ok=0
  for _ in $(seq 1 15); do
    if curl -fsS --max-time 6 "${TUNNEL_URL}/health" >/dev/null 2>&1; then tunnel_ok=1; break; fi
    sleep 2
  done
  if [ "$tunnel_ok" -ne 1 ]; then
    echo "warning: tunnel URL did not answer /health; see .work/tunnel.log" >&2
  fi
fi

echo ""
echo "手机测试：${BASE}/health"
echo "能打开 → 抽牌链接也能在手机上打开。"
echo "打不开 → 隧道没起来，看看 .work/tunnel.log。"
