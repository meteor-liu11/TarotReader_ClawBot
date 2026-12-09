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

write_env() {
  local base="$1"
  cat > .env <<EOF
PORT=8787
HOST=0.0.0.0
PUBLIC_BASE_URL=${base}
GATEWAY_MODE=mock
READING_MODE=template
OPENAI_API_KEY=
OPENAI_BASE_URL=https://api.openai.com/v1
OPENAI_MODEL=gpt-4o-mini
AGENT_ID=tarot
CHANNEL=workbuddy
EOF
}

start_server() {
  if curl -fsS --max-time 3 http://127.0.0.1:8787/health >/dev/null 2>&1; then
    pkill -f 'src/server.mjs' >/dev/null 2>&1 || true
    sleep 1
  fi
  nohup node src/server.mjs >.work/cloud-server.log 2>.work/cloud-server.err.log &
  for _ in $(seq 1 45); do
    sleep 1
    if curl -fsS --max-time 4 http://127.0.0.1:8787/health >/dev/null 2>&1; then return 0; fi
  done
  return 1
}

tunnel_candidates() {
  # 只认单层 *.lhr.life；排除 app/admin/www 这类控制台域名。
  grep -oE 'https://[a-zA-Z0-9-]+\.lhr\.life' .work/tunnel.log 2>/dev/null \
    | grep -vE '^https://(app|admin|www)\.lhr\.life$' | sort -u || true
}

start_tunnel() {
  if [ "${TAROT_TUNNEL:-1}" = "0" ]; then
    return 0
  fi
  if ! command -v ssh >/dev/null 2>&1; then
    echo "ssh not found; skipping tunnel." >&2
    return 0
  fi
  : > .work/tunnel.log
  echo "Starting localhost.run tunnel..." >&2
  nohup ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
    -o ServerAliveInterval=30 -o ExitOnForwardFailure=yes \
    -R 80:localhost:8787 nokey@localhost.run >.work/tunnel.log 2>&1 &
  for _ in $(seq 1 40); do
    sleep 1
    if [ -n "$(tunnel_candidates)" ]; then return 0; fi
  done
  echo "Tunnel did not print a valid URL; see .work/tunnel.log" >&2
  return 0
}

validate_tunnel() {
  local u="$1"
  local body
  for _ in $(seq 1 20); do
    body="$(curl -fsS --max-time 6 "$u/health" 2>/dev/null || true)"
    case "$body" in
      *'"cards"'*) return 0 ;;
    esac
    sleep 2
  done
  return 1
}

ensure_node || { echo "Failed to install Node.js 22+." >&2; exit 1; }
echo "node $(node -v)"

# 先用本机地址把后端拉起来，这样隧道建立时上游一定是活的。
write_env "http://127.0.0.1:8787"
if ! start_server; then
  echo "Backend did not start. See .work/cloud-server.err.log" >&2
  tail -n 30 .work/cloud-server.err.log >&2 || true
  exit 1
fi
echo "health: $(curl -fsS http://127.0.0.1:8787/health)"

BASE=""
if start_tunnel; then
  while IFS= read -r candidate; do
    [ -z "$candidate" ] && continue
    echo "checking tunnel: $candidate"
    if validate_tunnel "$candidate"; then
      BASE="$candidate"
      break
    fi
  done < <(tunnel_candidates)
fi

if [ -n "$BASE" ]; then
  echo "tunnel: $BASE"
else
  BASE="$(detect_public_ip_base)"
  echo "no working tunnel; base: $BASE" >&2
fi

write_env "$BASE"
if ! start_server; then
  echo "Backend restart failed. See .work/cloud-server.err.log" >&2
  tail -n 30 .work/cloud-server.err.log >&2 || true
  exit 1
fi

echo "health: $(curl -fsS http://127.0.0.1:8787/health)"
echo "public base: ${BASE}"
if [ -n "$BASE" ]; then
  echo "手机测试：${BASE}/health"
fi
if [ -n "$BASE" ] && [[ "$BASE" == https://* ]] && ! validate_tunnel "$BASE"; then
  echo "warning: tunnel stopped answering; see .work/tunnel.log" >&2
fi
echo ""
echo "能打开 → 抽牌链接也能在手机上打开。"
echo "打不开 → 看 .work/tunnel.log，免费隧道可能掉线或限流。"
