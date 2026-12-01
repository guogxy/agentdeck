#!/usr/bin/env bash
set -euo pipefail

# AgentDeck Antigravity Built-in Plugin — Zero-Xcode 1-Line Installer
# Usage: curl -fsSL https://guogxy.github.io/agentdeck/install.sh | bash

REPO="guogxy/agentdeck"
ARCHIVE_NAME="agentdeck-plugin-macos-universal.tar.gz"
DOWNLOAD_BASE="https://github.com/${REPO}/releases/latest/download"
INSTALL_ROOT="${HOME}/.gemini/config/plugins"
TARGET_DIR="${INSTALL_ROOT}/agentdeck"

IS_ZH=0
if [[ "${LANG:-}" == zh* ]] || [[ "$(defaults read -g AppleLocale 2>/dev/null || true)" == zh* ]]; then
  IS_ZH=1
fi

info() {
  printf "\033[1;36m==>\033[0m %s\n" "$1"
}

ok() {
  printf "\033[1;32m✔\033[0m %s\n" "$1"
}

err() {
  printf "\033[1;31m✘\033[0m %s\n" "$1" >&2
  exit 1
}

if [[ "$(uname -s)" != "Darwin" ]]; then
  if [[ "$IS_ZH" -eq 1 ]]; then
    err "当前一键安装脚本仅支持 macOS 系统。"
  else
    err "This installer currently supports macOS only."
  fi
fi

TMP_DIR="$(mktemp -d)"
cleanup() {
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT

if [[ "$IS_ZH" -eq 1 ]]; then
  info "正在下载 AgentDeck 内置插件通用安装包（支持 Apple 芯片与 Intel）…"
else
  info "Downloading AgentDeck universal macOS plugin bundle (arm64 + x86_64)..."
fi

curl -fsSL "${DOWNLOAD_BASE}/${ARCHIVE_NAME}" -o "${TMP_DIR}/${ARCHIVE_NAME}"
curl -fsSL "${DOWNLOAD_BASE}/${ARCHIVE_NAME}.sha256" -o "${TMP_DIR}/${ARCHIVE_NAME}.sha256"

if [[ "$IS_ZH" -eq 1 ]]; then
  info "正在校验安装包 SHA-256 完整性签名…"
else
  info "Verifying SHA-256 package checksum..."
fi

(cd "$TMP_DIR" && shasum -a 256 -c "${ARCHIVE_NAME}.sha256" >/dev/null)

tar -xzf "${TMP_DIR}/${ARCHIVE_NAME}" -C "$TMP_DIR"
xattr -dr com.apple.quarantine "${TMP_DIR}/agentdeck" 2>/dev/null || true

mkdir -p "$INSTALL_ROOT"
pkill -f "agentdeck-mcp" 2>/dev/null || true
sleep 0.3

rm -rf "$TARGET_DIR"
mv "${TMP_DIR}/agentdeck" "$TARGET_DIR"
chmod +x "${TARGET_DIR}/bin/agentdeck-mcp"
if [[ -f "${TARGET_DIR}/scripts/capture_ls_env.sh" ]]; then
  chmod +x "${TARGET_DIR}/scripts/capture_ls_env.sh"
fi

nohup "${TARGET_DIR}/bin/agentdeck-mcp" --plugin-root "$TARGET_DIR" --daemon >/dev/null 2>&1 &

echo ""
if [[ "$IS_ZH" -eq 1 ]]; then
  ok "AgentDeck 内置插件已安装至：${TARGET_DIR}"
  echo "  1. 打开电脑上的 Antigravity 应用（如已打开，插件会自动发现）"
  echo "  2. 点击左侧边栏「手机配对」图标（或在任意对话输入 /mobile-remote）"
  echo "  3. 打开 iPhone 上的 AgentDeck 扫码，即可建立端到端加密直连！"
else
  ok "AgentDeck plugin installed to: ${TARGET_DIR}"
  echo "  1. Open Antigravity on your Mac (auto-discovered immediately)"
  echo "  2. Click '手机配对' in the left sidebar (or type /mobile-remote)"
  echo "  3. Scan the QR code with AgentDeck on your iPhone to connect!"
fi
